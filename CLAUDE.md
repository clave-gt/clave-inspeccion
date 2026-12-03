# Instrucciones para agentes — Clave-Inspeccion

## Qué es este repo

App web de **levantamiento en campo e informe de inspección técnica de inmuebles** de Clave Construcción. 🟢 Verificado
(lectura de `README.md`, `index.html` y `app.js`, 2026-12-01): paquetes Esencial, Integral y Premium; inspección por
habitación con fotos, firmas en pantalla, GPS y mapa, informe imprimible, historial local, exportación `.json` y `.xlsx`
y subida directa a una carpeta de Drive.

- **Stack:** HTML, CSS y JS puro (`index.html`, `app.js`, `styles.css`, `assets/logo.png`). Sin build, sin backend,
  sin `package.json`. Dependencias por CDN (detalle en `AI_CONTEXT.md`).
- **Cómo se abre:** es estático. Se abre `index.html` en el navegador (o se sirve la carpeta con cualquier servidor
  estático). No hay comando de instalación. 🟢
- **Arquitectura:** `AI_CONTEXT.md`. **Producto:** `docs/PRD.md`. **Estado vivo:** `CURRENT_STATUS.md`.

## Reglas duras del repo

1. **Sin secretos en el código.** El token de Drive vive solo en el navegador (`localStorage`, clave
   `clave_inspeccion_drive_token_v1`): nunca se escribe en `app.js`, `index.html`, un `.env` versionado ni un documento.
   No se copia en ningún documento el ID completo de la carpeta de Drive: se nombra como «la carpeta configurada en
   `app.js`». Cambiar ese ID rompe la subida; no se toca sin decisión de Gerencia.
2. **Sin datos de clientes en git.** Inspecciones exportadas (`*_CLAVE.json`, `Base_de_Datos_CLAVE_*.json`), `.xlsx`,
   fotos y firmas no se versionan (`.gitignore`). Material de trabajo con datos va en `privado/`; lo generado para
   mandar afuera, en `buzon/salida/`.
3. **Marca según `Clave-Branding`.** La marca y el logo de la app (`CLAVE CONSTRUCCIÓN`, `assets/logo.png`) son los que
   puso el desarrollador externo; su conformidad con `Clave-Branding` está **sin decidir** (`docs/PENDIENTES.md`). No se
   rediseña la marca por cuenta propia.
4. **Lo no decidido se anota, no se decide.** Persistencia, publicación, dueño del proceso y marca están como preguntas
   para Gerencia en `docs/PRD.md` y `docs/PENDIENTES.md`.
5. **Desarrollador externo.** Este repo lo escribe también un desarrollador externo (autor git `zetinapaulo12-jpg`) que
   **no usa Claude Code**: sus commits no pasan por los hooks de `.claude/` ni `.githooks/` y se auditan desde el
   ecosistema (`Clave-Ecosistema`). Un agente que trabaje acá revisa `git log` antes de asumir que el código sigue como
   lo documenta `AI_CONTEXT.md`.
6. **`.claude/` y `.githooks/` no se editan acá**: los propaga el ecosistema.
7. **La visibilidad del repo y su publicación las decide Gerencia:** no se cambia la visibilidad ni se activa GitHub Pages
   desde una sesión ni sin decisión escrita en `docs/DECISIONES.md`.

## Reglas del ecosistema

- **Niveles de evidencia**, siempre completos y con color: 🟢 **Verificado** (prueba directa) · 🟡 **Inferido** ·
  🟠 **Hipótesis** · 🔵 **Conocimiento general**. No se decide sobre 🟡 ni 🟠; no se supone ni se adivina. Lo
  aprendido que sirva a más de un repo va a `docs/conocimiento/`.
- **Commit y push siempre**, con rutas explícitas (`git add <rutas>`, nunca `git add -A` ni `git add .`), en la rama
  principal. Una sesión por repo a la vez.
- **Regla cross-repo** (`ECOSISTEMA.md`, 2026-08-13): un agente puede tocar otros repos si informa el cambio en
  `ECOSISTEMA.md` (si mueve una frontera) y en el `CURRENT_STATUS.md` del repo afectado, en el mismo turno.
- **Infraestructura de datos:** ningún proyecto levanta su propio Postgres o Redis. Dónde vive cada base lo decide
  `Clave-Ecosistema/ECOSISTEMA.md` → «Infraestructura de datos». Este repo hoy no tiene base: usa `localStorage` y un
  `.xlsx` en Drive (pregunta abierta (a) en `docs/PRD.md`).
- **`buzon/entrada/`** es el buzón de entrada: al empezar la sesión se procesa lo que haya (destilar en
  `docs/conocimiento/`, original a `buzon/entrada/procesados/`; nada se borra).
- **Misiones:** prompts para Gerencia en `docs/misiones/gerencia/pendientes/`; notas para el ecosistema en
  `docs/misiones/ecosistema/` (`M##-fecha-tema.md`, `**Para:** Clave-Ecosistema`, `**Estado:** abierta`).
- Estructura de todo el repo: `Clave-Ecosistema/plantillas/ESTRUCTURA.md`. Lecciones del ecosistema:
  `Clave-Ecosistema/conocimiento/README.md`.

## Protocolo de Handoff

<!-- ecosistema:handoff · no se edita aquí: Clave-Ecosistema/plantillas/bloque_handoff.md, lo propaga scripts/propagar_bloque.py -->
**Norma del ecosistema (gana sobre cualquier otra línea de este archivo):** el handoff se hace **al cerrar toda
sesión que haya cambiado algo**, sin esperar a que se pida, y siempre **antes de las 23:45** (después trabaja el
turno de noche). Forma: `Clave-Ecosistema/plantillas/PLANTILLA_HANDOFF.md`. El pie se **reemplaza** en cada cierre:
una sola firma, una línea de "Parámetros usados" y **un** solo elemento de Flair (nunca "Firma anterior"). Hook `Stop`
(`.claude/verificar_handoff.sh`): bloquea si hay trabajo sin commitear o el pie apilado; si hay commits sin pushear
bloquea una vez y avisa al reintentar; avisa si la firma no es de hoy. `CURRENT_STATUS.md` = **solo las 7 secciones** de la
plantilla; lo demás va a su documento (backlog → `docs/PENDIENTES.md`, historial → `CHANGELOG.md`, contexto → `docs/`). **Lo que aprendas que sirva a otros repos**: misión
`docs/misiones/ecosistema/M##-…md` con `**Para:** Clave-Ecosistema` y `**Estado:** abierta`; el ecosistema la recoge solo.
Cómo trabajar con Gerencia (son reglas; se carga sola):
@.claude/gerencia.md
<!-- /ecosistema:handoff -->
