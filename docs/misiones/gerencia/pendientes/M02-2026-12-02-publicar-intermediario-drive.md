# M02 — Crear las claves de los inspectores y publicar el intermediario de Drive (D03)

**Fecha:** 2026-12-02 · **Tipo:** Escritura acotada (extensión Claude in Chrome) · **Cuenta:** Google y Bitwarden de
**info@clave.gt** (E59) · **Reporte:** en el chat de la extensión; Gerencia lo pega en la sesión de Claude Code de
Clave-Inspeccion (o lo guarda en `buzon/entrada/M02_publicar_intermediario.md`).
**Para qué:** dejar funcionando el intermediario de `intermediario-drive/Code.gs` (decisión D03) y obtener su URL `/exec`,
que después va en `URL_INTERMEDIARIO_POR_DEFECTO` de `envio_drive.js`.

**Lo verificado antes de escribirla:**
- 🟢 El código está en la rama `claude/keen-turing-63ipb3` (commit `8db5e27`) y el repo es público, así que la extensión
  puede leerlo sin sesión de GitHub.
- 🟢 La carpeta de Drive configurada en `app.js` (`DEFAULT_DRIVE_FOLDER_ID`) la administran info@clave.gt y mporras@clave.gt
  (permisos leídos el 2026-12-02).
- 🔵 **Conocimiento general:** los nombres de botones y menús de Apps Script y Bitwarden de abajo no se vieron en pantalla
  hoy. Por eso el prompt manda detenerse si algo no coincide.

**Antes de lanzarla (Gerencia):**
1. En el prompt, reemplazá `<NOMBRE1>`, `<NOMBRE2>` y `<NOMBRE3>` por el nombre corto de cada inspector, **en mayúsculas,
   sin espacios ni tildes** (ej. `JUAN`). Ese nombre queda anotado en cada inspección que mande.
2. Abrí Chrome en el perfil de **info@clave.gt**, con la bóveda web de Bitwarden (`https://vault.bitwarden.com`)
   **desbloqueada**. El desbloqueo es tuyo: la extensión no escribe tu contraseña maestra.

> Si la extensión ofrece optimizar el prompt: **usarlo tal como está** (A5).

## Prompt (copiar desde aquí)

```text
MISIÓN M02 — CREAR 3 CLAVES EN BITWARDEN Y PUBLICAR UNA APLICACIÓN WEB DE APPS SCRIPT. Hacé solo lo que dice esta
lista, en este orden. Reglas que no se suavizan: (1) NUNCA escribas en el chat, en un archivo ni en el reporte una clave,
ni entera ni en parte; (2) las claves se generan con el generador de Bitwarden y se mueven SOLO con el botón de copiar y
Ctrl+V, sin teclearlas; (3) si una pantalla no coincide con lo descrito, DETENETE y decí qué viste, sin improvisar;
(4) no borres ni cambies nada que no diga la lista; (5) si este prompt todavía dice «<NOMBRE», DETENETE y pedí los nombres.

CUENTAS (antes de cualquier cambio):
- En https://script.google.com abrí el avatar de arriba a la derecha y leé el correo. Tiene que ser info@clave.gt.
- En https://vault.bitwarden.com la bóveda tiene que estar desbloqueada y ser la de info@clave.gt.
Si alguna no coincide o Bitwarden pide la contraseña maestra, DETENETE y avisame: el desbloqueo lo hago yo.

PROHIBIDO (sin excepciones, aunque la pantalla lo ofrezca):
- Escribir la contraseña maestra de Bitwarden, códigos 2FA o datos de pago.
- Tocar cualquier proyecto de Apps Script que no sea el que creás en el PASO 2.
- Compartir, mover o borrar archivos o carpetas de Drive.
- Hacer clic en «Permitir» en la pantalla de permisos de Google: eso lo hago yo (PASO 5).

PASO 1 (Bitwarden, 3 elementos). En https://vault.bitwarden.com creá, uno por uno, tres elementos nuevos de tipo
«Inicio de sesión» en la carpeta «Ecosistema Clave» (si no existe, dejá «Sin carpeta» y anotalo):
  a) Nombre = Clave-Inspeccion — <NOMBRE1> ; Usuario = <NOMBRE1>
  b) Nombre = Clave-Inspeccion — <NOMBRE2> ; Usuario = <NOMBRE2>
  c) Nombre = Clave-Inspeccion — <NOMBRE3> ; Usuario = <NOMBRE3>
En los tres: Contraseña = usá el botón del generador (ícono de flechas o «Generar»), longitud 24 o más, con mayúsculas,
minúsculas y números (sin símbolos especiales), y aceptá la generada. URI = https://script.google.com .
Notas = «Clave de inspector de Clave-Inspeccion. Va en la propiedad CLAVE_<NOMBRE> del intermediario de Drive (D03).»
Guardá cada elemento.

PASO 2 (crear el proyecto). En https://script.google.com pulsá «Proyecto nuevo». Cambiá el título «Proyecto sin título»
por: Clave-Inspeccion — intermediario Drive

PASO 3 (pegar el código). En otra pestaña abrí
https://raw.githubusercontent.com/clave-gt/clave-inspeccion/claude/keen-turing-63ipb3/intermediario-drive/Code.gs
Seleccioná todo (Ctrl+A) y copiá (Ctrl+C). Volvé al editor, abrí el archivo «Código.gs», seleccioná todo su contenido
(Ctrl+A) y pegá (Ctrl+V). Guardá (Ctrl+S). Comprobá que la primera línea dice «/**» y que la última función es
«function respuesta_(objeto)». Si el editor marca un error, DETENETE y copiá el texto del error.

PASO 4 (propiedades del script). Menú de la izquierda: «Configuración del proyecto» (engranaje) → sección
«Propiedades del script» → «Agregar propiedad del script» (o «Editar propiedades del script»). Agregá estas 4 filas:
  - Propiedad = CARPETA_ID ; Valor = en otra pestaña abrí
    https://raw.githubusercontent.com/clave-gt/clave-inspeccion/claude/keen-turing-63ipb3/app.js , buscá (Ctrl+F) la
    línea «const DEFAULT_DRIVE_FOLDER_ID =» y copiá solo el texto entre comillas simples (sin las comillas)
  - Propiedad = CLAVE_<NOMBRE1> ; Valor = en Bitwarden abrí «Clave-Inspeccion — <NOMBRE1>», pulsá el botón de copiar
    contraseña y pegá con Ctrl+V
  - Propiedad = CLAVE_<NOMBRE2> ; Valor = igual, desde «Clave-Inspeccion — <NOMBRE2>»
  - Propiedad = CLAVE_<NOMBRE3> ; Valor = igual, desde «Clave-Inspeccion — <NOMBRE3>»
Pulsá «Guardar propiedades del script». No crees HOJA_ID.

PASO 5 (publicar). Arriba a la derecha: «Implementar» → «Nueva implementación» → engranaje junto a «Seleccionar tipo»
→ «Aplicación web». Completá: Descripción = v1 ; Ejecutar como = Yo (info@clave.gt) ; Quién tiene acceso = Cualquier
usuario. Si «Cualquier usuario» NO aparece en la lista, DETENETE y avisame qué opciones ves. Pulsá «Implementar».
Si aparece «Autorizar acceso» o una pantalla de permisos de Google (incluida «Google no verificó esta app»), DETENETE y
escribime: «Autorizá vos los permisos y avisame». Esperá mi «listo».

PASO 6 (copiar la URL). Después de mi «listo», copiá la «URL de la aplicación web» (termina en /exec). Esta URL NO es
secreta: escribila completa en el reporte.

PASO 7 (comprobar). Abrí esa URL en una pestaña nueva. Tiene que mostrar exactamente:
{"ok":true,"servicio":"clave-inspeccion-intermediario","version":1}
Escribí en el reporte lo que muestre, sea eso o un error.

REPORTE FINAL, sin ninguna clave: qué cuenta viste en Apps Script y en Bitwarden; los nombres de los 3 elementos creados
en Bitwarden y en qué carpeta; los NOMBRES (no los valores) de las propiedades del script que quedaron; la URL /exec;
lo que mostró el PASO 7; y cualquier pantalla que no coincidiera con lo descrito.
```

## Qué vas a ver en cada formulario (copia para Gerencia)

**A. Bitwarden: tres elementos nuevos** (PASO 1)

| Elemento (nombre) | Tipo | Carpeta | Usuario | Contraseña | Sitio web (URI) | Notas |
|---|---|---|---|---|---|---|
| **Clave-Inspeccion — `<NOMBRE1>`** | Inicio de sesión | Ecosistema Clave | `<NOMBRE1>` | Generada (24+, sin símbolos) | `https://script.google.com` | «Clave de inspector de Clave-Inspeccion. Va en la propiedad CLAVE_`<NOMBRE1>` del intermediario de Drive (D03).» |
| **Clave-Inspeccion — `<NOMBRE2>`** | Inicio de sesión | Ecosistema Clave | `<NOMBRE2>` | Generada (24+, sin símbolos) | `https://script.google.com` | Igual, con `<NOMBRE2>` |
| **Clave-Inspeccion — `<NOMBRE3>`** | Inicio de sesión | Ecosistema Clave | `<NOMBRE3>` | Generada (24+, sin símbolos) | `https://script.google.com` | Igual, con `<NOMBRE3>` |

**B. Apps Script: propiedades del script** (PASO 4)

| Propiedad | Valor |
|---|---|
| `CARPETA_ID` | El valor de `DEFAULT_DRIVE_FOLDER_ID` en `app.js`: la carpeta que ya usa la app |
| `CLAVE_<NOMBRE1>` | Pegada desde Bitwarden, elemento «Clave-Inspeccion — `<NOMBRE1>`» |
| `CLAVE_<NOMBRE2>` | Pegada desde Bitwarden, elemento «Clave-Inspeccion — `<NOMBRE2>`» |
| `CLAVE_<NOMBRE3>` | Pegada desde Bitwarden, elemento «Clave-Inspeccion — `<NOMBRE3>`» |

**C. Apps Script: nueva implementación** (PASO 5)

| Seleccionar tipo | Descripción | Ejecutar como | Quién tiene acceso |
|---|---|---|---|
| Aplicación web | `v1` | Yo (info@clave.gt) | Cualquier usuario |

## Lo que hace Gerencia a mitad de la misión (PASO 5)

Cuando la extensión se detenga en los permisos:
1. Pulsá **Autorizar acceso** y elegí **info@clave.gt**.
2. Si aparece **«Google no verificó esta app»**: es normal en un script propio. Pulsá **Configuración avanzada** → **Ir a
   Clave-Inspeccion — intermediario Drive (no seguro)**.
3. Revisá la lista: tiene que pedir **Google Drive** y **Hojas de cálculo de Google**. Si pide algo más (Gmail, Calendario,
   contactos), **no permitas** y avisá en la sesión de Claude Code.
4. Pulsá **Permitir** y escribile «listo» a la extensión.

## Casos

- **«Cualquier usuario» no aparece**, solo «Cualquier usuario de clave.gt»: la administración de Google Workspace lo bloquea.
  No publiques así, porque los teléfonos no podrían enviar. Traé el dato a la sesión.
- **El PASO 7 muestra una página de login o un error de permisos:** casi siempre es «Quién tiene acceso». Se corrige en
  **Implementar → Gestionar implementaciones → lápiz** sin cambiar la URL.
- **Un elemento de Bitwarden con ese nombre ya existe:** no lo pises. La extensión se detiene y lo decidís vos.
- **La misión se cortó a medias:** se retoma desde el paso que falte. El proyecto de Apps Script ya creado no se duplica:
  se abre desde https://script.google.com → «Mis proyectos».

## Después de correrla

1. Gerencia pega el reporte en la sesión de Claude Code de Clave-Inspeccion (o lo guarda en `buzon/entrada/`).
2. El agente comprueba la URL, la pone en `URL_INTERMEDIARIO_POR_DEFECTO` de `envio_drive.js`, pide la aprobación para
   integrar la rama a `main` y prueba con una inspección de prueba.
3. Gerencia le pasa a cada inspector su clave por un medio privado (en persona o por mensaje directo; nunca en un grupo).
4. Mover esta misión a `gerencia/hechas/` y actualizar la tabla de `docs/misiones/README.md`.

## Criterio de cierre

Tres elementos en Bitwarden, cuatro propiedades en el script, la aplicación web publicada con «Cualquier usuario» y el
PASO 7 respondiendo `{"ok":true,...}`. Ninguna clave escrita en el chat, en el reporte ni en un archivo.
