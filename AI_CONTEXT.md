# AI_CONTEXT — Clave-Inspeccion

Arquitectura y contexto durable. Nivel de evidencia: 🟢 = leído en el código el 2026-12-01 (`app.js` 3623 líneas,
`index.html` 933, `styles.css` 1635); 🟡 = deducido; 🔵 = conocimiento general.

## Qué es

App web estática de levantamiento en campo e informe de inspección técnica de inmuebles de Clave Construcción. 🟢 Sin
build, sin backend, sin `package.json`. Se abre `index.html`. Un solo documento HTML con pestañas (`switchTab`), un solo
`app.js` global (sin módulos ES: funciones sueltas y `onclick` en el HTML) y un `styles.css`.

## Archivos

| Archivo | Qué es |
|---|---|
| `index.html` | Marco de la app: encabezado, selector de paquete, 6 pestañas, modales (historial, agregar habitación, configuración de Drive), informe imprimible. 🟢 |
| `app.js` | Toda la lógica. 🟢 |
| `styles.css` | Estilos, incluido `@media print` y la navegación inferior móvil. 🟢 |
| `assets/logo.png` | Logo de la app. 🟢 |
| `envio_drive.js` | Envío de cada inspección al intermediario de Drive: clave de inspector, cola sin señal y reintentos (D03, 2026-12-02). 🟢 |
| `intermediario-drive/` | Código de Apps Script (`Code.gs`, `appsscript.json`) que se publica como aplicación web en la cuenta de Google de Clave. No corre desde el repo: se copia a script.google.com. 🟢 |

## Dependencias por CDN

🟢 `index.html`: **`xlsx-js-style@1.2.0`** (jsDelivr, genera los `.xlsx` con estilo) y **Google Fonts** (Inter, Plus Jakarta
Sans). En ejecución, `app.js` llama a: Google Maps (enlaces y `iframe` de mapa embebido sin clave de API),
`nominatim.openstreetmap.org` (geocodificación inversa del GPS) y `www.googleapis.com/upload/drive/v3` (subida a Drive).
Sin conexión, el `.xlsx` y las fuentes no cargan: 🟡 deducido (no se probó sin red).

## Estado y persistencia (`localStorage`)

🟢 Claves definidas en `app.js`:

| Clave | Qué guarda |
|---|---|
| `clave_inspeccion_current_v1` | El formulario en curso (`state`), con fotos (base64 JPEG comprimido por `compressImageFile`) y firmas (PNG base64). |
| `clave_inspeccion_history_v1` | Lista de formularios (la «Base de Datos» local). `syncCurrentToDatabaseSilent()` la actualiza en cada `saveState()` si el formulario tiene paquete, cliente o dirección. |
| `clave_inspeccion_drive_folder_v1` | URL de la carpeta de Drive elegida por el usuario (si no, la configurada en `app.js`). |
| `clave_inspeccion_drive_token_v1` | Token OAuth de Drive. 🟢 `app.js` solo lo **lee**: no hay campo en `index.html` que lo escriba (no hay coincidencias de «token» en `index.html`). Cómo llega ahí: 🟠 hipótesis (probablemente por consola del navegador). |

`saveState()` captura el error de cuota de `localStorage` y solo avisa por consola («posible límite por fotos»): 🟢 con
muchas fotos el guardado puede fallar sin aviso visible al usuario.

## Módulos de `app.js` (por orden del archivo)

1. **Esquemas** (líneas ~9-310): `SYSTEMS_SCHEMA` (equipos centrales y exterior), `ROOM_CATEGORIES_SCHEMA` (categorías por
   habitación), `DRONE_SCHEMA`, `MOISTURE_SCHEMA`.
2. **Estado** (`createDefaultState`, `createRoomObject`, `renderAll`): `state` con `id`, `package`
   (`esencial` | `integral` | `premium`), `meta` (folio, cliente, dirección, GPS…), `rooms`, `signatures`, `premium`.
   Habitaciones por defecto: sala-comedor, cocina, baño, recámara, patio.
3. **Persistencia e historial** (`saveState`, `loadCurrentFromStorage`, `getHistoryList`, `saveToHistoryExplicit`,
   `renderHistoryModalList`, `loadFromHistory`, `deleteFromHistory`, `resetNewInspection`).
4. **Importar/exportar `.json`** (`exportInspectionJSON` → `<folio>_CLAVE.json`; `exportFullDatabaseJSON` →
   `Base_de_Datos_CLAVE_<fecha>.json`; `importInspectionJSON`, `importFullDatabaseJSON` con `mergeDatabaseArray`).
5. **Paquetes y navegación** (`selectPackage`, `syncPackageUI`, `switchTab`, menú móvil). El paquete se bloquea al elegirse.
6. **Datos generales, GPS y mapa** (`updateMeta`, `geolocatePropertyGPS`, `locateAddressOnGoogleMaps`,
   `refreshGoogleMapEmbed`, foto de portada).
7. **Sistemas y habitaciones** (`renderSystemsChecklist`, `renderRoomsSidebar`, `renderActiveRoomPanel`, agregar,
   duplicar, borrar, filtrar habitaciones).
8. **Checklists** (`renderChecklistItemHTML`, `setItemStatus`, notas, etiquetas rápidas, fotos por ítem).
9. **Módulos Integral y Premium** (`renderIntegralModules`: dron, humedad, difícil acceso; `renderPremiumModules`: tour 360°
   como **enlace y cámara de captura escritos a mano**, dictamen legal). 🟢 La app **no captura ni aloja** el tour 360°:
   guarda un URL.
10. **Resumen, estadísticas y firmas** (`updateStatsBar`, `renderFindingsSummary`, `setupSingleSignaturePad` con `<canvas>`).
11. **Informe oficial** (`renderOfficialReportHTML`; se imprime con `window.print()`).
12. **Excel y Drive** (líneas ~2596-3600): `createFinishedWorkbookBlob` (libro de una inspección),
    `createMasterDatabaseWorkbookBlob` («base de datos maestra» de todo el historial), `downloadFinishedExcelWorkbook`,
    `downloadMasterDatabaseWorkbook`, `uploadBlobToDriveFolder` (POST multipart a la API de Drive con
    `Authorization: Bearer <token>`), `shareWorkbookToDriveApp` y `shareMasterDatabaseToDrive` (suben con token; si no hay
    token, usan `navigator.share` o descargan).
13. **Utilidades** (`escapeHtml`, `escapeAttr`, `showToast`).

## Subida a Drive

🟢 Flujo: `getDriveFolderUrl()` (URL guardada o `DEFAULT_DRIVE_FOLDER_URL`) → `extractDriveFolderId()` (si la URL no trae
`/folders/<id>`, vuelve al ID por defecto) → `uploadBlobToDriveFolder()`. El ID por defecto es una constante en `app.js`
(`DEFAULT_DRIVE_FOLDER_ID`) y se repite en `index.html`; **no se copia aquí**. No es un secreto, pero con quién está
compartida la carpeta es un tema abierto de Gerencia (TABLERO #95). Sin token, la subida devuelve `false` y la app cae a
descarga manual o a compartir del sistema.

## Envío por el intermediario (D03, 2026-12-02)

🟢 `exportFinishedWorkbookAndDrive()` llama primero a `encolarYEnviarInspeccionActual()` (`envio_drive.js`): agrega el `id`
a la cola `clave_inspeccion_cola_envio_v1` y la envía si hay dirección del intermediario y clave de inspector. La app manda
`{clave, inspeccion, fila}` (`fila` = `buildPayloadForFormState`) con `Content-Type: text/plain` para evitar la consulta
previa de CORS. El intermediario valida la clave contra las propiedades `CLAVE_<NOMBRE>`, guarda cada imagen `data:image/*`
como archivo, deja `inspeccion.json` con referencias `archivo:<nombre>` y agrega o actualiza la fila por `id` en la hoja
maestra (la crea la primera vez y guarda `HOJA_ID`). Un reenvío manda los archivos anteriores a la papelera de Drive y
los reescribe. Nuevas claves de `localStorage`: `clave_inspeccion_intermediario_url_v1`,
`clave_inspeccion_clave_inspector_v1`, `clave_inspeccion_cola_envio_v1`; y cada inspección del historial gana
`enviadoDrive`. La dirección del intermediario va en `URL_INTERMEDIARIO_POR_DEFECTO` (no es secreta).

## Qué no hay

🟢 Sin pruebas automáticas, sin linter, sin CI, sin `.env`, sin servidor propio (el intermediario es Apps Script), sin
login de usuarios (los inspectores se identifican con su clave al enviar), sin base de datos (lo compartido es la carpeta
de Drive y su hoja maestra).

## Historia y autoría

🟢 `git log`: 9 commits de `zetinapaulo12-jpg` entre 2026-10-20 y 2026-10-27, más el commit de hooks del ecosistema
(2026-12-01). Detalle en `CHANGELOG.md`. Los commits del desarrollador externo no pasan por los hooks de `.claude/`.
