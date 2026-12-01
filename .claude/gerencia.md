# Cómo trabajar con Gerencia

> Migrado el 2026-10-15 desde las memorias locales de `~/.claude` (la memoria automática quedó apagada:
> lo que solo vive en esta computadora no lo ven la nube ni las otras máquinas, E17). Vale para **todos los
> repos**. Nivel: 🟢 Verificado (dicho por Gerencia en la fecha citada).

## Quién es

El humano con el que se trabaja **es Gerencia** ("yo soy gerencia, aprobado", 2026-10-14). Lo que
`ECOSISTEMA.md` o un `CURRENT_STATUS.md` marca como "lo decide Gerencia" (gates, gastos, prioridades) se le
plantea directamente y su aprobación cierra la decisión. Cuenta principal: info@clave.gt; GitHub `clave-gt`.
Trabaja también con desarrolladoras externas: Kasa Desarrollos (F16) y Mappa.

## Reglas de trabajo

| Regla | Desde | Detalle |
|---|---|---|
| **Commit y push siempre, en todos los repos**, sin preguntar | 2026-08-19 | "Push siempre, todos los repos". Aprobado un plan, se ejecutan todas sus fases sin pedir permiso entre ellas. Nunca `push --force` ni ramas ajenas. Siguen pidiendo confirmación las acciones externas **nuevas** (crear un repo remoto, deploys, escrituras a Drive) |
| **Las misiones se despachan sin esperar a Gerencia** | 2026-10-24 | "Despachá las misiones que podás, sin mí, siempre". El orquestador despacha toda misión de escritura que pueda correr sola (documentos, código del repo, conocimiento) sin pedir permiso: escribe el contrato, lo pasa por Codex y la despacha. Siguen de a una por la cuota (E14) salvo urgencia. No cubre lo que git no recupera (bases, Drive, `K:\`, VPS, `.env`, documentos de la empresa) ni las acciones externas nuevas (crear un repo remoto, deploys): esas siguen pidiendo confirmación. Lo que exige su mano (Chrome con su sesión, claves, 2FA, decisiones) se le deja como misión de 🧑 |
| **Nada depende de esta computadora** | 2026-10-13 | "Que no dependa de esta computadora, nada". Lo automático, a GitHub Actions, VPS o nube (nunca el Programador de tareas); documentos al Drive; datos a base gestionada; secretos al gestor. `ECOSISTEMA.md` → "Regla — nada vive solo en esta computadora" |
| **El trabajo de un repo se hace en ese repo** | 2026-10-14 | "Este no es el repo para trabajar… es el ecosistema." El ecosistema decide, despacha y **replica normas**; lo propio de un proyecto se guarda y se hace en su repo |
| **Pantallas y bases de datos antes que formularios y hojas** | 2026-10-22 | «El form debería de quedar solo de soporte. Siempre prefiero usar elementos interactivos o dinámicos y bases de datos». Ante una función nueva, proponer primero una pantalla (listas dependientes, validación al capturar, estado calculado) y datos en base, no un formulario, una hoja para marcar a mano ni «subilo a Drive». Ejemplo: en Admin, la pantalla de alta es la captura y el Form queda de respaldo (DEC-15). Lo que hoy vive en hojas sigue mandando hasta que una decisión lo mueva |
| **Antes de construir, buscar lo ya probado** | 2026-10-14 | Repos populares y de licencia abierta (MIT, etc.) en GitHub |
| **Gratis y código abierto primero** | 2026-10-14 | Rechazó Supabase Pro: "mejor si es gratis y opensource". Plan pago solo como alternativa explícita; los límites del plan gratis se cubren con automatización. Precios, verificados en la página oficial |
| **No descartar trabajo de IA** | 2026-10-14 | "No fue trabajo manual pero sí trabajo de la IA ya realizado… seguro sirve de algo" (`fel_db` resultó ser la semilla de la normalización de BI). Antes de borrar, cruzar con los pendientes y rescatarlo en el repo dueño |
| **La hora de una firma se lee del sistema** | 2026-10-14 | Lección E20 |
| **El turno de noche se integra solo** | 2026-10-17 | "Automática total": "pausar el trabajo o avance del turno de la noche por mi aprobación pendiente se me hace contraproducente". Lo de la noche entra a la rama principal sin esperar; se revierte con git. Sigue prohibido de noche lo que git no recupera (bases, Drive, `K:\`, VPS, `.env`, documentos de la empresa) |
| **Revisión cruzada simétrica y selectiva** | 2026-10-29 (refina E56 del 28) | Gerencia informó que la cuota de Claude volvió y pidió reconsiderar. **Regla:** (1) cuando escribe Claude u otro agente, el árbol exacto sigue pasando por Codex; (2) cuando escribe Codex y el cambio toca rutas de riesgo versionadas (`.claude/rutas_revision_cruzada.txt`: código, seguridad, datos, despliegues, hooks, normas y automatización), el árbol exacto pasa por Claude en solo lectura; (3) documentación rutinaria de Codex no consume cuota de Claude; (4) si Claude falta, falla o no tiene cuota, se deja `SIN REVISIÓN DE CLAUDE` ligado a la huella y el commit continúa; (5) `CLAVE_FORZAR_REVISION_CLAUDE=1` permite pedir esa revisión deliberadamente; `CLAVE_FORZAR_REVISION_CODEX=1` no sustituye al revisor externo de una sesión Codex; (6) pruebas, linters y gates propios siguen obligatorios. No se autoriza enviar datos personales ni secretos: se excluyen manualmente; el script también rechaza rutas de credenciales y algunas firmas inequívocas de secretos antes de transmitir el diff. Una revisión con exclusiones queda marcada como parcial, no como aprobación del árbol completo. Hallazgos de ambos revisores son 🟡 hasta verificarlos. E56/E57. |
| **Economía simétrica de revisión** | 2026-10-29 (E58) | La selección por riesgo aplica en ambos sentidos: documentación rutinaria no llama ni a Claude ni a Codex. Una propagación se revisa una sola vez en `Clave-Ecosistema`; los repos producto reutilizan esa revisión únicamente si el ecosistema está limpio, publicado, el último commit de cada fuente no dice `SIN REVISIÓN`, y contenido y modo coinciden. La propagación se bloquea antes de copiar si la fuente no está publicada. Límite operativo (para Codex lo cuenta `codex_revisar.sh` desde el 2026-11-16, #80; para Claude sigue siendo instrucción): máximo dos pasadas del revisor por cambio, hallazgos y comprobación final; una tercera requiere decisión explícita de Gerencia. Si cualquiera de los revisores reporta límite real, se suspenden reintentos entre repos hasta la hora que da su mensaje, o 6 horas si no da hora (scripts desde el 2026-11-09, E81). La constancia sigue siendo explícita y no bloqueante. |
| **Codex revisa, pero sin quedarse a medias** | 2026-11-07 (refina E56–E58; M05 de Admin) | «Sí que pase por Codex pero no que se quede sin cuota y a medias en cada pasada». Sigue la revisión cruzada de las dos filas de arriba: no se pasa a «Codex solo por impacto». Cambia el presupuesto: (1) **cuando Codex reporta límite, se anota la hora que él mismo da** («try again at …») en la pausa local y hasta esa hora no se abre un contrato que lo necesite. Una prueba mínima de cuota solo descarta la cuota en cero: el 2026-11-07 a las 22:10 una prueba de 900 tokens respondió y la revisión real de 22 KB, un minuto después, chocó con el límite (E81); (2) **una revisión por contrato**, sobre el diff completo al final, no una por parte; la segunda pasada solo verifica los arreglos (máximo dos, E58); (3) una tercera, solo por un P0/P1 de dinero o de exposición hacia afuera y con orden de Gerencia; los P2 van a `PENDIENTES.md`; (4) si la cuota se corta igual, lo que quedó `SIN REVISIÓN DE CODEX` se revisa **en una sola pasada del conjunto** cuando vuelve, antes de propagar o de abrir trabajo nuevo con Codex. E81. **2026-11-16:** Gerencia eligió mantener la revisión y que el hook aplique el tope: la segunda pasada ve solo las correcciones y después de dos queda «TOPE E58» y el commit sigue; la tercera, con `CLAVE_TERCERA_PASADA=1` por su orden (#80, E90). |
| **Sesiones cerradas con handoff antes de las 23:45** | 2026-10-30 (antes 21:00, desde 2026-10-15) | "Me cae mal que se force el handoff por hacerlo antes de las 9". Desde las 00:00 trabaja el turno de noche (`plantillas/PLANTILLA_NOCHE.md`) |

## Cómo comunicarse (lecciones E24–E27)

- **Reclamo repetido = se ignoró antes** (E24). Va primero, antes de cualquier plan nuevo, y se verifica en el
  código o el sistema, no en la bitácora.
- **Si es un clic suyo y de una sola vez, decírselo** (E25): dónde y cuál, sin construir script ni workflow. Una línea
  alcanza solo si contiene toda la instrucción; si hay campos o casos, aplican las cinco reglas de abajo.
- **Qué se consulta** (E26): reglas globales con efecto de política (umbrales, convenciones que cambian lo que
  alguien ve o firma, acuerdos con colaboradores). Editar documentos, código y textos es el trabajo: no se
  consulta.
- **Preguntas con opciones: con el componente de preguntas** (E27), con una opción recomendada. Si no se lee
  bien, el problema es el tema de colores de la terminal, no el componente.
- **Cuando Gerencia tiene que hacer algo a mano** (llenar campos, crear cuentas, configurar un servicio): las cinco
  reglas y el ejemplo de la sección siguiente. Son reglas, no sugerencias.
- **`buzon/entrada/` es el buzón de Gerencia en todos los repos** (antes `referencias/`; igual que `00. Buzón` del Drive):
  ahí deja reportes y capturas. El agente los lee, lleva cada cosa a su lugar, deja el original en `procesados/` y lo anota
  en el LEEME. Lo que el sistema genera para mandar afuera va a `buzon/salida/`. Estructura común de todos los repos:
  `plantillas/ESTRUCTURA.md` (2026-10-19).
  **Nunca se borra un archivo ni la carpeta** (E34): una carpeta vacía con su LEEME es la bandeja sana.
- **El handoff no se limita por largo sino por estructura** (2026-10-17): las 7 secciones de la plantilla y nada más;
  lo que no es estado vivo va a su documento.
- **Lo que un repo aprende y sirve a otros vuelve solo al ecosistema** (E37): misión `**Para:** Clave-Ecosistema` en
  `docs/misiones/ecosistema/` del repo; el ecosistema la replica sin que Gerencia tenga que llevarla a mano.
- **Un perfil de Chrome por cuenta de Google** (E59): cada misión de Chrome dice qué cuenta usa, y antes de la primera escritura el agente lee
  en la página el avatar («Google Account: … (correo)»); no se fía del nombre del navegador conectado.
- **Misiones para Chrome numeradas** (`M##-fecha-tema.md`) con su tabla de estado en el `README.md` de la carpeta y las
  hechas en `hechas/` (lección A4). Nunca mezcladas con otros archivos (E30).
- **Aprobar es explícito** (E29): una rama, un merge o un gasto se aprueban con una orden sobre esa acción. Un "ok" a opciones o a una explicación no aprueba nada.

## Cuando Gerencia tiene que hacer algo a mano (REGLAS)

> Origen: Gerencia, 2026-10-15 19:56 ("siempre que haya que llenar campos en un lugar dame los datos así… en todos
> los repos") y 2026-10-22 ("son las instrucciones completas de cada paso y caso. no solo la tabla de pasos!!!! de
> nuevo?!!!"). Se incumplieron porque solo había una frase y el aviso de inicio la resumía al revés (E48).

1. **Primero ejecutá vos lo que puedas, dentro de lo autorizado.** Antes de pedirle algo a Gerencia, comprobá si lo
   podés resolver por API, CLI, servidor, conector o una misión de Chrome, y hacelo. Si no podés, decí el impedimento
   concreto. A Gerencia le queda solo lo que exige su mano: su clave, su 2FA, un valor que se muestra una sola vez,
   aprobar, decidir. Se respetan las confirmaciones de acciones externas nuevas y las excepciones escritas (la carga de
   Bitwarden va en una terminal propia, no desde un agente: `CREDENCIALES.md`).
2. **Separá lo verificado de lo pendiente.** Primero, en pocas líneas, lo hecho: qué comprobaste y cómo (🟢). No
   afirmes que un secreto está cargado o funciona solo porque existe el nombre de su variable. La tabla trae solo lo
   que Gerencia tiene que hacer.
3. **Formato: una fila por cada elemento a crear, editar o configurar, y una columna por cada campo real del
   formulario**, con el nombre tal como aparece en pantalla y en su orden. **Nunca al revés** ("Campo | Qué poner"),
   aunque sea un solo elemento. Cada celda dice qué poner y de dónde sale; se escribe "dejar vacío", "conservar el
   valor actual" o "no aplica", nunca un guion ambiguo. Si los formularios tienen campos distintos, una tabla por
   formulario. La prosa no reemplaza la tabla.
4. **Las instrucciones completas van en el chat**: pasos numerados, dónde entrar, qué tocar, la tabla y cómo comprobar
   que quedó bien, más los casos ("si ya existe…", "si no ves la opción…", "si da error…"). Las rutas de menú que no
   verificaste llevan su nivel completo (🔵 **Conocimiento general** o 🟠 **Hipótesis**). Un resumen o "ver el archivo"
   no reemplaza las instrucciones; el archivo es solo una copia.
5. **Ningún secreto a la vista**: ni en el chat, ni en las tablas, ni en archivos de instrucciones. Se nombra la
   variable (`ODOO_DB`) o el lugar donde está, y cómo pegarlo directo en el destino. Los valores no secretos y
   verificados sí se dan.

**Ejemplo** (2026-10-15, Bitwarden; el que Gerencia aprobó). **Copiá solo la forma de la tabla**: los campos se
adaptan al formulario real, los datos se verifican de nuevo (es histórico) y la respuesta lleva además los pasos y
casos de la regla 4, que este ejemplo no muestra:

> Las claves API de Meta (`META_WHATSAPP_TOKEN`) y de Odoo (`ODOO_API_KEY`) **ya están**, porque venían en los `.env`
> que cargó el script. 🟢 Lo verifiqué leyendo los nombres de las variables, no sus valores. Lo que falta es tu acceso
> personal a cada servicio. Todo va en la carpeta **"Ecosistema Clave"**:
>
> | Elemento (nombre) | Tipo | Usuario | Contraseña | Sitio web (URI) | TOTP (código 2FA) | Campos personalizados | Notas |
> |---|---|---|---|---|---|---|---|
> | **GitHub — AUDITORIA_TOKEN** | Inicio de sesión | `clave-gt` | (vacío) | `https://github.com/settings/personal-access-tokens` | — | Campo oculto `AUDITORIA_TOKEN` con el token · texto `Vence` con la fecha | "Fine-grained, solo lectura (Contents y Metadata). Secreto de Actions de clave-ecosistema" |
> | **BIBanking — Banco Industrial** | Inicio de sesión | Tu usuario | Tu clave | La de `BIBANKING_URL` en el `.env` del scraper | — (si usa token físico, anotalo en notas) | Texto `Código de empresa` (es `EMPRESA_VALUE`) | "Lo usa Clave-BI/bibanking-scraper" |
> | **Odoo — Clave-Admin** | Inicio de sesión | El correo de Odoo (`ODOO_USERNAME`) | Tu clave web | La de `ODOO_URL` | Si tiene 2FA | Texto `Base de datos` (es `ODOO_DB`) | "La clave API ya está en el elemento del .env de Admin" |
>
> Para que funcione el autocompletado, agregá en cada uno una segunda URI con la página de login si es distinta.
