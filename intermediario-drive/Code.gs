/**
 * Intermediario de Clave-Inspeccion → Google Drive (Apps Script, aplicación web).
 *
 * Recibe cada inspección que envía la app y la guarda en la carpeta de Drive de Clave:
 *   - una subcarpeta por inspección, con `inspeccion.json` (los datos) y cada foto y firma como archivo;
 *   - una sola hoja de cálculo maestra, con una fila por inspección (se actualiza si la inspección se reenvía).
 *
 * Nada secreto vive en este archivo. Todo se configura en «Configuración del proyecto → Propiedades del script»:
 *   CARPETA_ID       ID de la carpeta de Drive donde se guarda todo (obligatoria).
 *   CLAVE_<NOMBRE>   Una por inspector, p. ej. CLAVE_JUAN. El valor es su clave (mínimo 16 caracteres).
 *                    <NOMBRE> es lo que queda anotado como «inspector que envió».
 *   HOJA_ID          La crea este script la primera vez; no hace falta cargarla a mano.
 *
 * Para bloquear a un inspector: borrar su propiedad CLAVE_<NOMBRE>. El cambio vale de inmediato.
 */

const PREFIJO_CLAVE = 'CLAVE_';
const LARGO_MINIMO_CLAVE = 16;
const NOMBRE_SUBCARPETA = 'Inspecciones (app)';
const NOMBRE_HOJA_MAESTRA = 'Base de Datos de Inspecciones CLAVE (app)';
const NOMBRE_PESTANA = 'Inspecciones';
const COLUMNAS_FIJAS = ['id', 'enviadoEn', 'inspectorQueEnvio', 'carpetaUrl', 'archivosFotos'];

function doGet() {
  // Solo confirma que el servicio está publicado. No devuelve datos.
  return respuesta_({ ok: true, servicio: 'clave-inspeccion-intermediario', version: 1 });
}

function doPost(e) {
  try {
    if (!e || !e.postData || !e.postData.contents) return respuesta_({ ok: false, error: 'sin_datos' });

    let cuerpo;
    try {
      cuerpo = JSON.parse(e.postData.contents);
    } catch (err) {
      return respuesta_({ ok: false, error: 'json_invalido' });
    }

    const inspector = identificarInspector_(cuerpo.clave);
    if (!inspector) return respuesta_({ ok: false, error: 'clave_invalida' });

    if (cuerpo.accion === 'verificar') {
      return respuesta_({ ok: true, inspector: inspector });
    }

    const inspeccion = cuerpo.inspeccion;
    if (!inspeccion || typeof inspeccion !== 'object') return respuesta_({ ok: false, error: 'sin_inspeccion' });
    const id = String(inspeccion.id || '');
    if (!/^[A-Za-z0-9_-]{1,80}$/.test(id)) return respuesta_({ ok: false, error: 'id_invalido' });

    const lock = LockService.getScriptLock();
    lock.waitLock(30000);
    try {
      const resultado = guardarInspeccion_(inspeccion, cuerpo.fila || {}, inspector);
      return respuesta_(Object.assign({ ok: true, inspector: inspector }, resultado));
    } finally {
      lock.releaseLock();
    }
  } catch (err) {
    console.error(err);
    return respuesta_({ ok: false, error: 'error_servidor', detalle: String((err && err.message) || err) });
  }
}

// ---------------------------------------------------------------------------
// Identificación del inspector
// ---------------------------------------------------------------------------

function identificarInspector_(clave) {
  if (typeof clave !== 'string' || clave.length < LARGO_MINIMO_CLAVE) return null;
  const props = PropertiesService.getScriptProperties().getProperties();
  const recibida = huella_(clave);
  let encontrado = null;
  Object.keys(props).forEach(function (nombre) {
    if (nombre.indexOf(PREFIJO_CLAVE) !== 0) return;
    const valor = String(props[nombre] || '');
    if (valor.length < LARGO_MINIMO_CLAVE) return;
    // Se comparan huellas SHA-256 para no comparar el texto de la clave carácter por carácter.
    if (huella_(valor) === recibida) encontrado = nombre.substring(PREFIJO_CLAVE.length);
  });
  return encontrado;
}

function huella_(texto) {
  const bytes = Utilities.computeDigest(Utilities.DigestAlgorithm.SHA_256, texto, Utilities.Charset.UTF_8);
  return Utilities.base64Encode(bytes);
}

// ---------------------------------------------------------------------------
// Guardado en Drive
// ---------------------------------------------------------------------------

function guardarInspeccion_(inspeccion, fila, inspector) {
  const props = PropertiesService.getScriptProperties();
  const carpetaId = props.getProperty('CARPETA_ID');
  if (!carpetaId) throw new Error('Falta la propiedad CARPETA_ID');

  const raiz = DriveApp.getFolderById(carpetaId);
  const contenedor = obtenerSubcarpeta_(raiz, NOMBRE_SUBCARPETA);
  const hoja = obtenerHojaMaestra_(raiz, props);
  const id = String(inspeccion.id);
  const filaExistente = buscarFilaPorId_(hoja, id);

  const carpeta = obtenerCarpetaInspeccion_(contenedor, hoja, filaExistente, inspeccion);
  // Si la inspección se reenvía, sus archivos anteriores van a la papelera (se recuperan desde Drive) y se reescriben.
  const anteriores = carpeta.getFiles();
  while (anteriores.hasNext()) anteriores.next().setTrashed(true);

  const contador = { n: 0 };
  const limpia = extraerImagenes_(inspeccion, carpeta, contador, 'inspeccion');
  const enviadoEn = new Date();
  limpia.registroDrive = {
    inspectorQueEnvio: inspector,
    enviadoEn: enviadoEn.toISOString()
  };
  carpeta.createFile('inspeccion.json', JSON.stringify(limpia, null, 2), MimeType.PLAIN_TEXT);

  escribirFila_(hoja, filaExistente, {
    id: id,
    enviadoEn: enviadoEn,
    inspectorQueEnvio: inspector,
    carpetaUrl: carpeta.getUrl(),
    archivosFotos: contador.n
  }, fila);

  return { carpetaUrl: carpeta.getUrl(), archivos: contador.n + 1 };
}

function obtenerSubcarpeta_(padre, nombre) {
  const it = padre.getFoldersByName(nombre);
  return it.hasNext() ? it.next() : padre.createFolder(nombre);
}

function obtenerCarpetaInspeccion_(contenedor, hoja, filaExistente, inspeccion) {
  if (filaExistente) {
    const url = String(hoja.getRange(filaExistente, columnaDe_(hoja, 'carpetaUrl')).getValue() || '');
    const m = url.match(/\/folders\/([A-Za-z0-9_-]+)/);
    if (m) {
      try {
        const carpeta = DriveApp.getFolderById(m[1]);
        if (!carpeta.isTrashed()) return carpeta;
      } catch (err) {
        // La carpeta ya no existe: se crea otra.
      }
    }
  }
  const meta = inspeccion.meta || {};
  const nombre = [meta.folio || 'SIN-FOLIO', meta.date || '', limpiarNombre_(meta.clientName || 'Sin cliente'), inspeccion.id]
    .filter(function (x) { return x; })
    .join(' — ');
  return contenedor.createFolder(nombre);
}

// Recorre la inspección: cada imagen (data:image/...) se guarda como archivo y en el JSON queda su nombre.
function extraerImagenes_(valor, carpeta, contador, ruta) {
  if (typeof valor === 'string') {
    const m = valor.match(/^data:(image\/(png|jpeg|jpg|webp));base64,(.+)$/);
    if (!m) return valor;
    contador.n++;
    const extension = m[2] === 'jpeg' ? 'jpg' : m[2];
    const nombre = ('000' + contador.n).slice(-3) + '_' + limpiarNombre_(ruta).slice(0, 80) + '.' + extension;
    const blob = Utilities.newBlob(Utilities.base64Decode(m[3]), m[1], nombre);
    carpeta.createFile(blob);
    return 'archivo:' + nombre;
  }
  if (Array.isArray(valor)) {
    return valor.map(function (v, i) { return extraerImagenes_(v, carpeta, contador, ruta + '-' + (i + 1)); });
  }
  if (valor && typeof valor === 'object') {
    const salida = {};
    Object.keys(valor).forEach(function (k) {
      salida[k] = extraerImagenes_(valor[k], carpeta, contador, ruta === 'inspeccion' ? k : ruta + '-' + k);
    });
    return salida;
  }
  return valor;
}

function limpiarNombre_(texto) {
  return String(texto)
    .replace(/[\\/:*?"<>|#%]/g, '')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 60);
}

// ---------------------------------------------------------------------------
// Hoja maestra
// ---------------------------------------------------------------------------

function obtenerHojaMaestra_(raiz, props) {
  const hojaId = props.getProperty('HOJA_ID');
  let libro = null;
  if (hojaId) {
    try {
      libro = SpreadsheetApp.openById(hojaId);
    } catch (err) {
      libro = null;
    }
  }
  if (!libro) {
    libro = SpreadsheetApp.create(NOMBRE_HOJA_MAESTRA);
    DriveApp.getFileById(libro.getId()).moveTo(raiz);
    props.setProperty('HOJA_ID', libro.getId());
  }
  let hoja = libro.getSheetByName(NOMBRE_PESTANA);
  if (!hoja) {
    hoja = libro.getSheets()[0];
    hoja.setName(NOMBRE_PESTANA);
  }
  if (hoja.getLastRow() === 0) {
    hoja.appendRow(COLUMNAS_FIJAS);
    hoja.setFrozenRows(1);
    hoja.getRange(1, 1, 1, COLUMNAS_FIJAS.length).setFontWeight('bold');
  }
  return hoja;
}

function encabezados_(hoja) {
  const ultima = hoja.getLastColumn();
  return ultima ? hoja.getRange(1, 1, 1, ultima).getValues()[0].map(String) : [];
}

function columnaDe_(hoja, nombre) {
  return encabezados_(hoja).indexOf(nombre) + 1;
}

function buscarFilaPorId_(hoja, id) {
  const ultima = hoja.getLastRow();
  if (ultima < 2) return 0;
  const ids = hoja.getRange(2, 1, ultima - 1, 1).getValues();
  for (let i = 0; i < ids.length; i++) {
    if (String(ids[i][0]) === id) return i + 2;
  }
  return 0;
}

function escribirFila_(hoja, filaExistente, fijas, fila) {
  const datos = Object.assign({}, fila, fijas);
  let encabezado = encabezados_(hoja);
  const nuevas = Object.keys(datos).filter(function (k) { return encabezado.indexOf(k) < 0; });
  if (nuevas.length) {
    hoja.getRange(1, encabezado.length + 1, 1, nuevas.length).setValues([nuevas]).setFontWeight('bold');
    encabezado = encabezado.concat(nuevas);
  }
  const valores = encabezado.map(function (k) { return protegerCelda_(datos[k]); });
  const numeroFila = filaExistente || hoja.getLastRow() + 1;
  hoja.getRange(numeroFila, 1, 1, valores.length).setValues([valores]);
}

// Evita que un texto que empieza con =, +, - o @ se interprete como fórmula.
function protegerCelda_(valor) {
  if (valor === undefined || valor === null) return '';
  if (valor instanceof Date || typeof valor === 'number' || typeof valor === 'boolean') return valor;
  const texto = String(valor);
  return /^[=+\-@]/.test(texto) ? "'" + texto : texto;
}

function respuesta_(objeto) {
  return ContentService.createTextOutput(JSON.stringify(objeto)).setMimeType(ContentService.MimeType.JSON);
}
