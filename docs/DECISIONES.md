# Decisiones — Clave-Inspeccion

Una entrada por decisión, numerada `D##`. No se borra ninguna: si cambia, se agrega otra que la reemplaza.

## D01 — El repo adopta la estructura del ecosistema sin tocar el código de la app
- **Fecha:** 2026-12-01 · **Decidió:** Gerencia («se agregaron nuevos repositorios al ecosistema, aplicá la metodología de
  trabajo a los repos nuevos»); ejecutó una sesión headless (TABLERO #95).
- **Contexto:** el repo llegó escrito por un desarrollador externo, sin documentos de norma, handoff ni buzón.
- **Decisión:** se agrega la envoltura de `plantillas/ESTRUCTURA.md`. El código (`app.js`, `index.html`, `styles.css`,
  `assets/`) y el ID de la carpeta de Drive no se modifican.
- **Consecuencias:** lo no decidido (persistencia, publicación, dueño del proceso, marca) queda como pregunta para Gerencia
  en `docs/PRD.md` y `docs/PENDIENTES.md`; no se resuelve por cuenta del agente.

## D02 — El repo pasa a privado
- **Fecha:** 2026-12-01 · **Decidió:** Gerencia (orden registrada en el contrato de la misión #95). 🟢 Al momento de escribir
  esto el repo seguía público; el cambio lo hace Gerencia en GitHub, no esta sesión.
- **Contexto:** el repo es público y la carpeta de Drive está escrita en el código.
- **Decisión:** pasar a privado.
- **Consecuencias:** pregunta (b) del PRD (dónde se publica la app para el campo) queda abierta.

## D03 — Cada inspección se guarda en la carpeta de Drive por un intermediario de Apps Script, con una clave por inspector
- **Fecha:** 2026-12-02 · **Decidió:** Gerencia, con el componente de preguntas («Sí, Drive con 3 claves»), después de
  comparar Drive con intermediario frente a una base en Neon. Responde, **como provisional**, la pregunta (a) del PRD.
- **Contexto:** las inspecciones viven solo en el teléfono de cada inspector; la subida directa de `app.js` exige un token
  de Drive que ninguna pantalla carga (🟢) y crea un archivo «base maestra» nuevo por teléfono en cada subida (🟢).
- **Decisión:** la app envía la inspección completa a una aplicación web de Apps Script (`intermediario-drive/`), que guarda
  una subcarpeta por inspección (`inspeccion.json`, fotos y firmas como archivos) y una sola hoja maestra con una fila por
  inspección. Cada uno de los 3 inspectores tiene su clave, guardada en las propiedades del script y en Bitwarden, nunca en
  el código. Sin señal, la inspección queda en cola en el teléfono y se envía sola después (`envio_drive.js`).
- **Consecuencias:** no hay cuentas nuevas ni costo. La regla «pantallas y bases de datos antes que hojas» se cumple a
  medias: el `inspeccion.json` de cada carpeta deja la puerta abierta para cargar todo a la base del área (Neon, decisión
  del ecosistema del 2026-11-18) cuando Gerencia lo pida. Publicar el intermediario en la cuenta de Google es acción de
  Gerencia.

## D04 — El repo queda público para publicar la app con GitHub Pages (reemplaza D02)
- **Fecha:** 2026-12-02 · **Decidió:** Gerencia («lo que hice fue poner público el repo de github para compartir la app»;
  el link es solo para los inspectores, no para clientes). 🟢 `gh api`: repo público y `has_pages: true`.
- **Consecuencias:** GitHub Pages no tiene login: cualquiera con el link abre la app vacía (los datos siguen en cada
  teléfono y en Drive). 🟢 La carpeta de Drive configurada no está compartida públicamente (permisos leídos el
  2026-12-02: dos cuentas de Clave y el correo del desarrollador externo). Por eso el intermediario exige clave. Pasar a un
  link con login (Cloudflare Access) queda como pendiente, sin decidir.

## D05 — La app se publica en el VPS de Clave-Bot, con login por correo (Cloudflare Access), y el repo vuelve a privado (reemplaza D04)
- **Fecha:** 2026-12-03 · **Decidió:** Gerencia («montemos la app en vps»). El login por correo con Cloudflare Access es la
  opción que el agente recomendó; Gerencia no eligió entre esa y usuario y contraseña en Caddy, así que se puede cambiar
  antes de correr la M03 sin rehacer el montaje.
- **Contexto:** #99 del ecosistema: Gerencia ordenó volver a privado, y en el plan gratis eso apaga GitHub Pages (E103: una
  orden de visibilidad sin alternativa de publicación se revierte). 🟢 El VPS de Clave-Bot (InterServer, 2 núcleos, 8 GB)
  ya publica `chat.` y `n8n.claveinmuebles.com` con Caddy y usaba unos 12 GB de 156 (auditoría 2026-11).
- **Decisión:** Caddy del VPS sirve solo los archivos de la app (`index.html`, `app.js`, `styles.css`, `assets/`) en
  `inspeccion.claveinmuebles.com`. El VPS descarga `main` del repo con una llave de solo lectura cada pocos minutos.
  Cloudflare (nube naranja, solo para ese subdominio) pide el correo de cada inspector y le manda un código; Caddy rechaza
  todo lo que no venga de Cloudflare. `chat.` y `n8n.` siguen en «solo DNS» (decisión de Clave-Bot del 2026-10-10).
- **Consecuencias:** costo $0. El cambio de Caddy lo hace una sesión de Clave-Bot (dueño del VPS) desde una computadora con
  Tailscale, validando la configuración antes de recargar para no tumbar el chat de clientes. El repo vuelve a privado
  (M10 del ecosistema) **después** de que la app responda en el VPS. Las inspecciones siguen yendo a Drive como hoy.
  Misiones: M03 (Chrome, Cloudflare) y M04 (sesión de Clave-Bot, VPS).

## D06 — La app en el VPS queda abierta: sin login (corrige D05)
- **Fecha:** 2026-12-03 · **Decidió:** Gerencia («olvidemos el acceso, que el que tenga el link pueda usar la app, ahorita solo
  necesito migrar la app a vps»).
- **Decisión:** no se usa Cloudflare Access ni usuario y contraseña. El registro `inspeccion` queda en «DNS only» y Caddy sirve
  la app a quien tenga el link, solo con los archivos de la app (`index.html`, `app.js`, `envio_drive.js`, `styles.css`,
  `assets/`). Lo demás de D05 sigue: VPS de Clave-Bot, `inspeccion.claveinmuebles.com`, actualización desde `main` con llave de
  solo lectura y repo de vuelta a privado.
- **Consecuencias:** 🟢 la app no guarda datos en el servidor: cada inspección queda en el teléfono y la sube a Drive quien tenga
  acceso a la carpeta, así que abrir el link no expone inspecciones. Administrar usuarios desde una pantalla queda para cuando
  Gerencia lo pida (`docs/PENDIENTES.md`).
