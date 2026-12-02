# M01 — Clave-Inspeccion guarda en Drive por intermediario y se publica con GitHub Pages

**Para:** Clave-Ecosistema
**Estado:** abierta
**Origen:** sesión de nube del 2026-12-02 (decisiones D03 y D04 de `docs/DECISIONES.md`).

## Qué cambió (actualizar `ECOSISTEMA.md`)

1. **Persistencia (fila del mapa de bases, hoy «Ninguna (`localStorage` + .xlsx en el Drive)»).** 🟢 Gerencia eligió como
   provisional un intermediario de Apps Script en su cuenta de Google: cada inspección queda en una subcarpeta de la carpeta
   de Drive configurada en `app.js` y en una hoja maestra única. Cada uno de los 3 inspectores tiene su clave (propiedades
   del script y Bitwarden). No hay base gestionada: pasar a la base del área en Neon queda abierto.
2. **Publicación (hoy «Sin publicación declarada»).** 🟢 GitHub Pages activo y repo **público** por decisión de Gerencia del
   2026-12-02 (`gh api`: `private: false`, `has_pages: true`). Reemplaza la orden del 2026-12-01 de pasar a privado
   (tabla de repos, línea de `clave-gt/clave-inspeccion`). El link es solo para inspectores, pero Pages no tiene login.

## Lección que sirve a otros repos

- 🔵 Desde el navegador, un POST a una aplicación web de Apps Script con `Content-Type: text/plain` evita la consulta previa
  de CORS (que Apps Script no responde) y lee bien la respuesta JSON. 🟢 Aplicado en `envio_drive.js`; falta probarlo
  contra el intermediario publicado.
