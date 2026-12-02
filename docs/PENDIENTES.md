# Pendientes — Clave-Inspeccion

Backlog del proyecto (lo que no frena la siguiente tarea). Lo que sí la frena va en `CURRENT_STATUS.md` → Bloqueadores.
Evidencia: 🟢 verificado en el código o el `git log` el 2026-12-01; 🟡 inferido; 🟠 hipótesis.

## Decisiones de Gerencia (preguntas; no se deciden acá)

- [ ] **(a) Persistencia.** Hoy `localStorage` por teléfono + `.xlsx` en Drive como «base de datos maestra». Choca con
  «pantallas y bases de datos antes que formularios y hojas» y «nada depende de esta computadora». ¿Provisional o base
  gestionada? La base la decide el ecosistema (Gate 2). Ver `docs/PRD.md` (a).
- [ ] **(b) Publicación — PRIORITARIA (#99).** 🟢 El repo volvió a ser público con GitHub Pages el 2026-12-02 (15:10 GT);
  Gerencia ordenó volver a privado (lo hace con la M10 del ecosistema; quién lo cambió no está verificado). Sin alternativa de
  publicación la orden se revierte (E102). Opciones sin decidir: (1) Cloudflare Pages u otro hosting estático gratis que acepte
  repos privados (🔵 verificar en la página oficial); (2) abrir `index.html` desde el Drive o el teléfono, sin hosting;
  (3) volver a público como excepción escrita. Si se usa en campo desde Pages, avisar al desarrollador externo antes del
  cambio. Ver `docs/PRD.md` (b).
- [ ] **(c) Dueño del proceso y fronteras** con `Clave-Presupuestos` y `Clave-360` (el paquete Premium promete un tour 360° que
  la app solo enlaza). Pedir al ecosistema un análisis de frontera (`analista-frontera`) antes de construir nada.
- [ ] **(d) Marca.** «CLAVE CONSTRUCCIÓN», logo y tipografías propios frente a `Clave-Branding`.
- [ ] **(e) Fila #95 del TABLERO.** Pasar el repo a privado (lo hace Gerencia en GitHub) y revisar con quién está compartida la
  carpeta de Drive configurada en `app.js`.
- [ ] **(f) Token de Drive.** ¿Quién lo emite y cómo se pega en el navegador? 🟢 No hay campo en `index.html` para escribirlo;
  `app.js` solo lo lee de `localStorage`.

## Deuda técnica (🟢 observada; no se toca código en esta misión)

- [ ] Patrones del `.gitignore` para los `.json` exportados: 🟢 `app.js` sí tiene nombres reconocibles (`<folio>_CLAVE.json`,
  `Base_de_Datos_CLAVE_<fecha>.json`) y se ignoran. Si el desarrollador cambia el nombre, actualizar `.gitignore`.
- [ ] El guardado en `localStorage` falla en silencio al superar la cuota (`saveState`, solo `console.warn`): con fotos, riesgo
  de perder datos sin que el usuario lo sepa.
- [ ] El ID de la carpeta de Drive está duplicado en `app.js` e `index.html`; hoy no es secreto, pero cambiarlo exige tocar
  dos sitios.
- [ ] `exportInspectionCSV()` llama a la exportación `.xlsx`: el nombre ya no corresponde a lo que hace.
- [ ] Sin pruebas, sin linter y sin CI. Dependencia por CDN sin verificación de integridad (`xlsx-js-style@1.2.0`): 🟢 el
  `<script>` de `index.html` no lleva atributo `integrity`.
- [ ] Los commits del desarrollador externo no pasan por los hooks: auditar `git log` desde el ecosistema.

## Ideas

- [ ] 🟠 Hipótesis, sin pedir aún: enlazar hallazgos de la inspección con un presupuesto (depende de (c)).
