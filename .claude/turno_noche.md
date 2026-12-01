# Turno de noche — instrucciones de la rutina del repo

> Copia canónica: `clave-ecosistema/plantillas/turno_noche.md`, propagada a `.claude/turno_noche.md` de cada
> repo por `scripts/propagar_hook.ps1`. No se edita en el repo: se cambia en el ecosistema y se propaga.
> Norma completa (horarios, `NOCHE.md`, clases): `clave-ecosistema/plantillas/PLANTILLA_NOCHE.md`.

Turno de noche desatendido. Nadie está mirando: no hay a quién preguntar.

**Datos de arranque.** Rama principal = la rama en la que arrancás (`rama=$(git branch --show-current)`).
Hay **dos pasadas** por noche (00:30 y 02:30 GT): cada una hace lo que haya y la siguiente retoma lo
que la cuota haya cortado. "Fecha de la noche" = la fecha de Guatemala (`date -u -d '-6 hours'`); entre las 00 y las
04 h, la de ayer. Fuera de 00-04 h es una **prueba**: trabajá igual y decilo en el resumen. Después de las **04:40**
no empieces ítems nuevos (a las 05:07 está programada la auditoría). Antes del primer commit activá los hooks:
`git config core.hooksPath .githooks`. Sin Codex, `commit-msg` agrega sola «SIN REVISIÓN DE CODEX» (E47, E68).

1. **Handoff vigente.** Último commit de trabajo: `trabajo=$(bash .claude/ultimo_trabajo.sh)` (si sale vacío, no
   hay trabajo: seguí al paso 2). El script deja fuera la norma que propaga el ecosistema **solo si el commit lleva
   su marca y además toca únicamente archivos de norma** (`.claude/`, `.githooks/`, `NOCHE.md`, `CLAUDE.md`, los LEEME de
   `buzon/`); una misión despachada que toca otra cosa sí cuenta (E38, E43). Último handoff:
   `git log -1 --format=%H -- CURRENT_STATUS.md`.
   Si el de trabajo es **posterior** al del handoff (`git merge-base --is-ancestor <trabajo> <handoff>` falla), la
   sesión del día quedó sin handoff: escribí un **HANDOFF FORZADO** según la plantilla de handoff del ecosistema, a
   partir de `git log` y los diffs desde el último handoff, marcado "Handoff forzado por el turno de noche: la sesión
   de <fecha> quedó sin handoff". No continúes la tarea de esa sesión (era con Gerencia). Commit y push a la rama
   principal.
2. **Leé `NOCHE.md`.** Si no existe, no es de esta noche o no tiene ítems `pendiente` ni `en curso`: terminá aquí, sin más
   cambios (una llamada: las pasadas sin trabajo no gastan).
3. **Leé `CLAUDE.md`, `CURRENT_STATUS.md` y `docs/conocimiento/README.md`; seguí sus reglas.** Hacé SOLO los ítems
   `pendiente` (T1 primero, después T2; la columna Turno ordena, no espera a una hora), en orden de la tabla, hasta
   terminarlos. Commiteá **y marcá en `NOCHE.md` cada ítem al terminarlo**: si la cuota corta la pasada, lo hecho
   queda y la pasada siguiente retoma el resto (reinicio automático). Si un ítem `Depende de` algo no cumplido,
   dejalo `bloqueado` y seguí: el orquestador lo destraba en su revisión.
   - **Marca al empezar (E45, E46):** antes de trabajar un ítem, marcálo `en curso` en `NOCHE.md`, commit y push. Si
     algo lo corta y lo ves (permiso negado, prueba que no pasa, falta un dato), marcálo `fallido: <motivo>` antes de
     seguir con el próximo. Un ítem que ya encontrás `en curso` quedó de una pasada cortada: retomalo y decilo en su
     resultado («retomado: la pasada anterior se cortó»). Un `git mv` negado por permisos no se reintenta: `fallido`.
   - **[main]:** commit y push a la rama principal (desde el 2026-10-17 es la clase de todo ítem: integración
     automática). El último commit de cada ítem lleva el bloque "Para Gerencia" de abajo.
   - **[revisión]:** trabajá en la rama `noche/<fecha de la noche>` (creala desde la principal o seguí la
     existente); commit y push a esa rama. Volvé a la principal al terminar. El **último commit de cada ítem**
     lleva en el cuerpo este bloque, en palabras de Gerencia (sin jerga), para que el Panel lo muestre en la ficha:
     ```
     Para Gerencia:
     - Qué es: <una frase: qué hiciste y para qué>
     - Para Gerencia: <qué cambia para ella; "nada operativo" si no cambia nada>
     - Riesgo: <solo documentos | cambia una regla del repo | toca código>
     - Destraba: <# de la cola o tarea que avanza; "—" si nada>
     - Sigue: <qué viene después y quién lo hace>
     - Decisiones: <lo que deja para Gerencia, separado por "; "; "—" si nada>
     - Pruebas: <qué corriste y el resultado; "no aplica" si es solo documentación>
     ```
   - **Nunca:** producción a mano, decisiones de Gerencia, gasto, credenciales, mensajes, nada irreversible. Si un ítem lo
     exige, marcálo `fallido: necesita a Gerencia`.
   - **Despliegue (Gerencia, 2026-11-07):** solo el que hace el workflow versionado del repo al recibir tu push, con las
     pruebas en verde. Nunca `clasp`, `vercel`, `ssh` ni otro despliegue a mano. Después del push mirá las corridas **de ese commit**
     (`gh run list -c "$(git rev-parse HEAD)" -L 10`, si `gh` está) y esperá cada una con `gh run watch <id> --exit-status`;
     `-L 1` solo mira la última del repo, que puede ser otra. Si una falla, el ítem queda `fallido: <enlace de la corrida>`
     y no se reintenta. Si no aparece ninguna corrida para ese commit, el ítem dice «sin corrida de despliegue».
4. En la rama principal, marcá cada ítem en `NOCHE.md` (`hecho <hash>` / `fallido: <motivo>` / `bloqueado`) y
   commiteá `NOCHE.md`.
5. Si cambiaste algo en la rama principal además de `NOCHE.md`, **o si algún ítem quedó `fallido`**, cerrá con el handoff en `CURRENT_STATUS.md`
   (REEMPLAZÁ el pie, E22), marcado "turno de noche (rutina, pasada de las HH:MM)". La firma la escribe
   `bash .claude/firma_handoff.sh "turno de noche (rutina, pasada de las HH:MM) — <qué se hizo>"`, nunca a mano
   (E20, E42); después del commit, `bash .claude/firma_handoff.sh --verificar` tiene que salir 0 (si no, corregí y
   commiteá de nuevo). `git add` con
   rutas, nunca `-A`. Push de todo: el hook `Stop` no te deja cerrar con commits sin pushear.
   **El handoff entero, no solo una tabla** (E53): lo que hiciste sale de "Siguiente tarea" y del **prompt de
   reanudación** (si no, la sesión de mañana lo repite), los números de pruebas quedan al día, y un ítem `fallido`
   que vuelve a manos del día (p. ej. "necesita a Gerencia" o permisos) queda escrito en Siguiente tarea o
   Bloqueadores con su contrato y su motivo: `NOCHE.md` se reescribe cada noche y ahí se pierde.
6. **Resumen final:** ítems hechos con hash, fallidos con motivo, rama noche si la hubo, si hubo handoff forzado.
