// ============================================================================
// ENVÍO AUTOMÁTICO DE CADA INSPECCIÓN A DRIVE (por el intermediario de Apps Script)
// ----------------------------------------------------------------------------
// La app manda la inspección completa (datos, fotos y firmas) al intermediario de
// `intermediario-drive/Code.gs`, que la guarda en la carpeta de Drive de Clave y
// agrega o actualiza su fila en la hoja maestra.
//
// - La clave de cada inspector NO vive en el código: el inspector la escribe una
//   vez en su teléfono y queda en localStorage (CLAVE_INSPECTOR_KEY).
// - Sin señal, la inspección queda en una cola local y se envía sola al volver la
//   conexión, al abrir la app o con el botón «Enviar pendientes».
// - Depende de funciones globales de app.js: getHistoryList, buildPayloadForFormState,
//   syncCurrentToDatabaseSilent, showToast y la variable `state`.
// ============================================================================

// Dirección de la aplicación web publicada (termina en /exec). No es secreta: sin clave válida
// el intermediario rechaza todo. Se completa al publicar el intermediario.
const URL_INTERMEDIARIO_POR_DEFECTO = '';

const URL_INTERMEDIARIO_KEY = 'clave_inspeccion_intermediario_url_v1';
const CLAVE_INSPECTOR_KEY = 'clave_inspeccion_clave_inspector_v1';
const COLA_ENVIO_KEY = 'clave_inspeccion_cola_envio_v1';

let envioEnCurso = false;

function getUrlIntermediario() {
  return (localStorage.getItem(URL_INTERMEDIARIO_KEY) || URL_INTERMEDIARIO_POR_DEFECTO || '').trim();
}

function getClaveInspector() {
  return (localStorage.getItem(CLAVE_INSPECTOR_KEY) || '').trim();
}

function getColaEnvio() {
  try {
    const raw = localStorage.getItem(COLA_ENVIO_KEY);
    const lista = raw ? JSON.parse(raw) : [];
    return Array.isArray(lista) ? lista : [];
  } catch (e) {
    return [];
  }
}

function setColaEnvio(lista) {
  try {
    localStorage.setItem(COLA_ENVIO_KEY, JSON.stringify(lista));
  } catch (e) {
    console.warn('No se pudo guardar la cola de envío:', e);
  }
  actualizarEstadoEnvioUI();
}

function encolarInspeccion(id) {
  if (!id) return;
  const cola = getColaEnvio();
  if (!cola.includes(id)) cola.push(id);
  setColaEnvio(cola);
}

// Se llama al terminar una inspección (botón «Terminar / Subir a Drive»).
function encolarYEnviarInspeccionActual() {
  if (typeof syncCurrentToDatabaseSilent === 'function') syncCurrentToDatabaseSilent();
  encolarInspeccion(state.id);
  if (!getUrlIntermediario() || !getClaveInspector()) {
    showToast('🔑 Inspección en cola. Falta configurar la clave de inspector para enviarla a Drive.', 'info');
    return;
  }
  enviarPendientes();
}

function buscarInspeccionPorId(id) {
  if (typeof state !== 'undefined' && state && state.id === id) return state;
  return getHistoryList().find(item => item.id === id) || null;
}

async function enviarUnaInspeccion(inspeccion) {
  const cuerpo = {
    clave: getClaveInspector(),
    inspeccion,
    fila: buildPayloadForFormState(inspeccion)
  };
  // text/plain evita la consulta previa de CORS, que Apps Script no responde.
  const res = await fetch(getUrlIntermediario(), {
    method: 'POST',
    headers: { 'Content-Type': 'text/plain;charset=utf-8' },
    body: JSON.stringify(cuerpo),
    redirect: 'follow'
  });
  if (!res.ok) throw new Error('HTTP ' + res.status);
  return res.json();
}

async function enviarPendientes() {
  if (envioEnCurso) return;
  if (!getUrlIntermediario() || !getClaveInspector()) {
    actualizarEstadoEnvioUI();
    return;
  }
  if (navigator.onLine === false) {
    actualizarEstadoEnvioUI('Sin conexión: se enviará al volver la señal.');
    return;
  }

  envioEnCurso = true;
  actualizarEstadoEnvioUI('Enviando a Drive…');
  let enviadas = 0;
  let ultimoError = '';

  try {
    for (const id of getColaEnvio()) {
      const inspeccion = buscarInspeccionPorId(id);
      if (!inspeccion) {
        // Se borró del historial del teléfono: no hay nada que enviar.
        setColaEnvio(getColaEnvio().filter(x => x !== id));
        continue;
      }
      try {
        const r = await enviarUnaInspeccion(inspeccion);
        if (r && r.ok) {
          setColaEnvio(getColaEnvio().filter(x => x !== id));
          marcarEnviada(id, r);
          enviadas++;
        } else {
          ultimoError = (r && r.error) || 'respuesta_desconocida';
          if (ultimoError === 'clave_invalida') break; // con otra clave fallarían todas igual
        }
      } catch (err) {
        ultimoError = 'sin_conexion';
        break; // sin red no tiene sentido seguir con las demás
      }
    }
  } finally {
    envioEnCurso = false;
  }

  if (enviadas) showToast(`☁️ ${enviadas} inspección(es) guardada(s) en Drive`, 'success');
  if (ultimoError === 'clave_invalida') {
    showToast('🔑 La clave de inspector no es válida. Revisala en «Subir a Drive».', 'error');
  } else if (ultimoError === 'sin_conexion') {
    showToast('📶 Sin conexión con Drive: la inspección queda en cola y se enviará sola.', 'info');
  } else if (ultimoError) {
    showToast('⚠️ Drive no guardó la inspección (' + ultimoError + '). Queda en cola.', 'error');
  }
  actualizarEstadoEnvioUI();
}

function marcarEnviada(id, respuesta) {
  try {
    const lista = getHistoryList();
    const item = lista.find(x => x.id === id);
    if (item) {
      item.enviadoDrive = { en: new Date().toISOString(), carpetaUrl: respuesta.carpetaUrl || '' };
      localStorage.setItem(STORAGE_HISTORY_KEY, JSON.stringify(lista));
    }
  } catch (e) {
    console.warn('No se pudo marcar la inspección como enviada:', e);
  }
}

// ---------------------------------------------------------------------------
// Configuración en pantalla (sección del modal «Subir a Drive»)
// ---------------------------------------------------------------------------

function cargarConfigEnvioUI() {
  const url = document.getElementById('intermediario-url');
  if (url) url.value = getUrlIntermediario();
  const clave = document.getElementById('clave-inspector');
  if (clave) clave.value = '';
  actualizarEstadoEnvioUI();
}

async function guardarConfigEnvio() {
  const url = (document.getElementById('intermediario-url')?.value || '').trim();
  const clave = (document.getElementById('clave-inspector')?.value || '').trim();

  if (url && !/^https:\/\/script\.google\.com\/macros\/s\/[A-Za-z0-9_-]+\/exec$/.test(url)) {
    showToast('La dirección debe ser la de la aplicación web de Apps Script (termina en /exec).', 'error');
    return;
  }
  if (url) localStorage.setItem(URL_INTERMEDIARIO_KEY, url);
  else localStorage.removeItem(URL_INTERMEDIARIO_KEY);

  if (clave) {
    if (clave.length < 16) {
      showToast('La clave de inspector tiene al menos 16 caracteres.', 'error');
      return;
    }
    // Se comprueba antes de guardarla, para no dejar una clave equivocada en el teléfono.
    try {
      const res = await fetch(getUrlIntermediario(), {
        method: 'POST',
        headers: { 'Content-Type': 'text/plain;charset=utf-8' },
        body: JSON.stringify({ accion: 'verificar', clave }),
        redirect: 'follow'
      });
      const r = await res.json();
      if (!r.ok) {
        showToast('🔑 Clave no válida. No se guardó.', 'error');
        return;
      }
      localStorage.setItem(CLAVE_INSPECTOR_KEY, clave);
      showToast(`✅ Clave guardada. Inspector: ${r.inspector}`, 'success');
    } catch (e) {
      showToast('📶 No se pudo comprobar la clave (sin conexión o dirección incorrecta). No se guardó.', 'error');
      return;
    }
  }
  const campo = document.getElementById('clave-inspector');
  if (campo) campo.value = '';
  actualizarEstadoEnvioUI();
  enviarPendientes();
}

function borrarClaveInspector() {
  localStorage.removeItem(CLAVE_INSPECTOR_KEY);
  showToast('Clave de inspector borrada de este teléfono.', 'info');
  actualizarEstadoEnvioUI();
}

function actualizarEstadoEnvioUI(mensaje) {
  const el = document.getElementById('estado-envio-drive');
  if (!el) return;
  const pendientes = getColaEnvio().length;
  const partes = [];
  partes.push(getClaveInspector() ? '🔑 Clave de inspector guardada en este teléfono' : '🔑 Sin clave de inspector');
  if (!getUrlIntermediario()) partes.push('falta la dirección del intermediario');
  partes.push(pendientes ? `${pendientes} inspección(es) pendiente(s) de enviar` : 'nada pendiente de enviar');
  if (mensaje) partes.push(mensaje);
  el.textContent = partes.join(' · ');
}

window.addEventListener('online', () => enviarPendientes());
document.addEventListener('DOMContentLoaded', () => {
  actualizarEstadoEnvioUI();
  // Reintenta lo que haya quedado en cola en una visita anterior.
  setTimeout(enviarPendientes, 1500);
});
