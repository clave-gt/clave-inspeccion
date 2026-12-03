# Pendientes — Clave-Inspeccion

Backlog del proyecto (lo que no frena la siguiente tarea). Lo que sí la frena va en `CURRENT_STATUS.md` → Bloqueadores.
Evidencia: 🟢 verificado en el código o el `git log` el 2026-12-01; 🟡 inferido; 🟠 hipótesis.

## Decisiones de Gerencia (preguntas; no se deciden acá)

- [x] **(a) Persistencia.** Respondida como provisional el 2026-12-02 (D03): Drive por intermediario. Queda abierto pasar a la
  base del área en Neon cuando Gerencia lo pida. Planteo original: Hoy `localStorage` por teléfono + `.xlsx` en Drive como «base de datos maestra». Choca con
  «pantallas y bases de datos antes que formularios y hojas» y «nada depende de esta computadora». ¿Provisional o base
  gestionada? La base la decide el ecosistema (Gate 2). Ver `docs/PRD.md` (a).
- [x] **(b) Publicación.** Respondida el 2026-12-03 (D05): VPS de Clave-Bot detrás de Cloudflare Access, repo privado.
  Falta ejecutarlo (misiones M03 y M04). Planteo de #99:
   🟢 El repo volvió a ser público con GitHub Pages el 2026-12-02 (15:10 GT);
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

- [ ] **(g) Link con login.** 2026-12-03: D05 lo proponía con Cloudflare Access y D06 lo descartó por ahora (link abierto).
  Si vuelve, Gerencia pidió que agregar o quitar inspectores sea una **pantalla**, no una lista escrita a mano: propuesta
  🟠 sin decidir, pantalla «Administrar inspectores» solo para info@clave.gt que cambia el grupo de Access por medio de n8n en
  el VPS, o un grupo de Google si los inspectores tienen `@clave.gt`.
- [ ] **(h) Retirar la subida con token.** Con el intermediario (D03), `uploadBlobToDriveFolder` y el token de
  `localStorage` sobran. Se retiran cuando el intermediario funcione en campo; avisar al desarrollador externo.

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

- [ ] 🟢 **Recursión infinita sin la librería de Excel** (hallado el 2026-12-02 en una prueba sin red): si `xlsx-js-style` no
  carga, `createFinishedWorkbookBlob` llama a `exportInspectionCSV`, que llama a `downloadFinishedExcelWorkbook`, que vuelve
  a `createFinishedWorkbookBlob` hasta «Maximum call stack size exceeded». El envío a Drive de D03 ocurre antes y no se ve
  afectado. Código del desarrollador externo: no se tocó.

## Ideas

- [ ] 🟠 Hipótesis, sin pedir aún: enlazar hallazgos de la inspección con un presupuesto (depende de (c)).
