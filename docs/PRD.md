# PRD — Clave-Inspeccion

> **Borrador para revisión de Gerencia** (🟡 hasta que Gerencia lo apruebe). Armado con lo que el repo ya decía (`README.md`,
> `index.html`, `app.js`, `git log`) el 2026-12-01. No lo escribió Gerencia: el producto lo construyó un desarrollador externo.

## Problema

🟡 Clave Construcción vende inspecciones técnicas de inmuebles y necesita levantar la información en campo (teléfono o
tablet), con evidencia fotográfica, y entregar un informe al cliente. El repo no declara qué proceso reemplazaba (papel,
hojas sueltas u otro): 🟠 hipótesis, sin dato.

## Usuarios

🟢 Según `README.md` e `index.html`: el **inspector** (levanta en campo), el **perito colegiado** (firma el dictamen del
paquete Premium) y el **cliente** (firma de conformidad y recibe el informe).

## Alcance (lo que hace hoy, 🟢 verificado en el código)

- Tres paquetes: **Esencial** (estructura visible, instalaciones, acabados, equipamiento, informe con fotos), **Integral**
  (+ registro con dron, humedad, áreas de difícil acceso), **Premium** (+ tour 360° y dictamen técnico con respaldo legal).
- Inspección por habitación (agregar, duplicar, borrar, filtrar) con checklist por categoría, notas y fotos.
- GPS, geocodificación inversa y mapa embebido de la dirección.
- Firmas en pantalla (inspector y cliente).
- Informe oficial imprimible (`window.print()`).
- Historial local y respaldos `.json`; exportación `.xlsx` con estilo, individual y «base de datos maestra»; subida a una
  carpeta de Drive con un token pegado en el navegador.

## Qué no hace

- 🟢 **No captura ni aloja el tour 360°:** solo guarda un enlace y el nombre de la cámara. Quién construye el tour: ver
  pregunta (c).
- 🟢 No tiene backend, usuarios ni base compartida: cada teléfono guarda lo suyo.
- 🟡 No calcula presupuesto ni cotización. Si el hallazgo debe pasar a un presupuesto, eso toca a `Clave-Presupuestos`
  (frontera sin definir; pregunta (c)).

## Cómo se mide el éxito

🟠 Sin métricas declaradas. Propuesta para que Gerencia confirme o cambie: (1) inspecciones levantadas y entregadas por mes;
(2) tiempo desde la visita hasta el informe entregado; (3) porcentaje de inspecciones que llegan a la base maestra sin
pasos manuales.

## Preguntas abiertas para Gerencia (no se deciden acá)

**(a) Persistencia.** ✅ **Respondida como provisional el 2026-12-02 (D03):** cada inspección va a la carpeta de Drive
por un intermediario de Apps Script, con una clave por inspector. Lo que sigue es el planteo original. 🟢 Hoy: `localStorage` en cada teléfono + un `.xlsx` en Drive como «base de datos maestra». Choca con
«pantallas y bases de datos antes que formularios y hojas» y con «nada depende de esta computadora» (un teléfono perdido
o un navegador limpiado pierde las inspecciones no exportadas; 🟢 el guardado falla en silencio al llenarse la cuota).
¿Se mantiene como solución provisional o se pasa a base gestionada? Si es base gestionada, **la decide el ecosistema**
(`ECOSISTEMA.md` → «Infraestructura de datos»; este repo no levanta Postgres ni Redis).

**(b) Dónde se publica para usarla en campo.** ✅ **Respondida el 2026-12-02 (D04):** GitHub Pages, repo público, link solo
para inspectores. Lo que sigue es el planteo original. 🟢 No hay URL declarada (sin GitHub Pages, verificado por el orquestador
2026-12-01) y el repo pasa a privado (orden de Gerencia, TABLERO #95). ¿Dónde la abre el inspector en el teléfono? ¿Quién
la publica y bajo qué dominio? Opciones a evaluar por el ecosistema; no se elige acá.

**(c) Dueño del proceso y fronteras.** ¿Quién es el dueño del proceso de inspección? ¿Dónde termina este repo y empieza
`Clave-Presupuestos` (de un hallazgo a una cotización)? ¿Y `Clave-360`? 🟢 El paquete Premium **promete** un tour 360°
que esta app solo enlaza. Falta el análisis de frontera con ambos repos (🟡: no se leyeron sus roadmaps desde este repo).

**(d) Marca.** 🟢 La app usa «CLAVE CONSTRUCCIÓN» y un logo propio (`assets/logo.png`) y tipografías propias (Inter, Plus
Jakarta Sans). ¿Es la marca vigente frente a `Clave-Branding`? Hasta que se decida, no se cambia.

**(e) Carpeta de Drive** (TABLERO #95). 🟢 Su ID está en `app.js` e `index.html`. Gerencia revisa con quién está compartida.
Subida con token: ¿quién emite el token y cómo se pega en el navegador? 🟢 No hay campo en la interfaz para pegarlo.

## Dependencias y fronteras

- 🟢 Externas: `xlsx-js-style@1.2.0` (jsDelivr), Google Fonts, Google Maps, Nominatim (OpenStreetMap), API de Google Drive.
- 🟡 Repos relacionados: `Clave-Presupuestos`, `Clave-360`, `Clave-Branding` (ver preguntas (c) y (d)).

## Documentos de detalle

`AI_CONTEXT.md` (arquitectura) · `docs/ROADMAP.md` · `docs/DECISIONES.md` · `docs/PENDIENTES.md` · `README.md`.
