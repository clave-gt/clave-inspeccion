# Changelog — Clave-Inspeccion

Historial. Lo más reciente primero. Nivel de evidencia: 🟢 = `git log` leído el 2026-12-01.

## 2026-12-03 — Publicación en el VPS de Clave-Bot (D05)

- 🟢 Solo documentos y misiones. Gerencia decidió montar la app en el VPS de InterServer de Clave-Bot (D05, reemplaza D04),
  en `inspeccion.claveinmuebles.com`. Misiones M03 (Chrome, Cloudflare) y M04 (sesión de Clave-Bot, montaje en el VPS). Se integró `main` (#99 del ecosistema) en la rama de trabajo.
- 🟢 Gerencia informó que la app ya sube a Drive cuando el usuario tiene acceso a la carpeta; la M02 queda en espera.
- 🟢 D06, el mismo día: sin login. La M03 queda solo como registro DNS y la M04 sirve la app abierta (solo sus archivos).

## 2026-12-02 — Envío de cada inspección a Drive (D03) y publicación en GitHub Pages (D04)

- 🟢 Nuevo `intermediario-drive/` (Apps Script: carpeta por inspección, fotos y firmas como archivos, hoja maestra única,
  una clave por inspector) y `envio_drive.js` (clave en el teléfono, cola sin señal, reintento al volver la conexión).
  `app.js` gana dos líneas de enganche e `index.html` una sección en el modal de Drive. Probado con servicios de Google
  simulados y en Chromium sin red real; falta la prueba con el intermediario publicado.
- 🟢 Gerencia publicó la app con GitHub Pages y el repo quedó público (D04, reemplaza D02).

## 2026-12-02 — Registro de la vuelta a privado y de la pregunta de publicación (TABLERO #99)

- 🟢 Solo documentos. El repo volvió a ser público con GitHub Pages el 2026-12-02 (15:10 GT); Gerencia ordenó volver a privado
  (M10 del ecosistema, pendiente de Gerencia). La pregunta (b) «dónde se publica» pasa a prioritaria en `docs/PRD.md` y
  `docs/PENDIENTES.md`, con tres opciones sin decidir. `CLAUDE.md` gana la regla dura 7 (visibilidad y Pages los decide Gerencia).

## 2026-12-01 — Incorporación a la norma del ecosistema (TABLERO #95)

- 🟢 Se agregan `CLAUDE.md`, `AI_CONTEXT.md`, `CURRENT_STATUS.md`, este `CHANGELOG.md`, `docs/` (PRD, ROADMAP, DECISIONES,
  PENDIENTES, conocimiento, misiones), `buzon/` y `.gitignore`, según `Clave-Ecosistema/plantillas/ESTRUCTURA.md`.
  `README.md` se conserva y gana una sección «Estructura». No se tocó código de la app.
- 🟢 Antes, el mismo día (`b5b631c`): el orquestador propagó los hooks canónicos (`.claude/`, `.githooks/`).

## Historia previa, resumida desde `git log` (autor `zetinapaulo12-jpg`, 2026-10-20 a 2026-10-27)

- **2026-10-27** (`177e6be`) — Carpeta de Google Drive por defecto configurada para la subida automática.
- **2026-10-20** (`c2cdaf4`) — Gestor de base de datos acumulativa de formularios y exportación de la «base de datos
  maestra» `.xlsx` para Drive.
- **2026-10-20** (`274d26a`) — Se reemplaza Apps Script por un generador de libro `.xlsx` con estilo y subida directa a Drive.
- **2026-10-20** (`94c7bda`) — GPS y mapa interactivo de Google Maps en la información del inmueble.
- **2026-10-20** (`f60e65b`) — Navegación inferior estilo app móvil, menú superior compacto, optimización táctil.
- **2026-10-20** (`1218eb2`) — Mejora de UX/UI: barra de progreso, filtros por habitación, acordeones, avisos (toast).
- **2026-10-20** (`f88bed7`) — Integración con Google Sheets y exportación directa a Excel/CSV (luego reemplazada por `274d26a`).
- **2026-10-20** (`d317f30`) — El tipo de formulario se bloquea al elegirse; opciones múltiples marcadas en verde.
- **2026-10-20** (`303b8cc`) — Primera versión: app web de inspección técnica de CLAVE CONSTRUCCIÓN.
