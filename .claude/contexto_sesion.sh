#!/usr/bin/env bash
# Revisado por Codex el 2026-11-06, sin hallazgos: cambios de la sesión de nube del 4 (3ca5262, 8bff0a5).
#
# Contexto al iniciar una sesión (hook SessionStart). Copia canónica del ecosistema:
# plantillas/contexto_sesion.sh → se propaga con scripts/propagar_hook.ps1.
#
# QUÉ HACE
#   Le cuenta al AGENTE (no al humano) el estado del repo antes de empezar: si el
#   turno de noche avanzó, si hay ramas nocturnas esperando aprobación, si hay
#   commits sin pushear, si la firma del handoff es vieja y si se acerca el corte.
#   Si el árbol está limpio y el remoto avanzó, trae los cambios (pull --rebase).
#
# POR QUÉ
#   Lección E23: lo que un hook imprime con salida 0 en Stop no lo ve el agente. En
#   SessionStart sí: la salida estándar entra como contexto. Nunca bloquea.
#
set -u
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || true
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

# Revisión cruzada (Gerencia, 2026-10-29): Claude u otro autor pasa por Codex; los cambios Codex que tocan rutas de
# riesgo pasan por Claude. Si el revisor no tiene cuota, queda constancia y no bloquea. git no usa el hook hasta que
# se le dice, y eso es por clon: se enciende acá en cada sesión.
# Solo si el repo lo trae y no tiene otra configuración que se perdería: otro core.hooksPath, o hooks propios en
# .git/hooks que .githooks/ no encadena (encadena pre-commit, pre-merge-commit y commit-msg). Si no, se avisa.
if [ -f .githooks/pre-commit ] && [ -f .claude/codex_revisar.sh ]; then
    ruta_hooks=$(git config core.hooksPath 2>/dev/null || true)
    ajenos=$(ls "$(git rev-parse --git-dir)/hooks" 2>/dev/null | grep -vE '\.sample$|^(pre-commit|pre-merge-commit|commit-msg)$' | tr '\n' ' ')
    if [ -n "$ruta_hooks" ] && [ "$ruta_hooks" != ".githooks" ]; then
        echo "- AVISO: core.hooksPath es '$ruta_hooks', no .githooks: la revision obligatoria de Codex NO corre en este clon."
    elif [ -z "$ruta_hooks" ] && [ -n "$ajenos" ]; then
        echo "- AVISO: hooks propios en .git/hooks ($ajenos) que .githooks no encadena: no se activo la revision de Codex."
    elif [ -z "$ruta_hooks" ]; then
        git config core.hooksPath .githooks
    fi
fi

# Guatemala es UTC-6 todo el año.
hoy=$(date -u -d '-6 hours' '+%Y-%m-%d' 2>/dev/null || date '+%Y-%m-%d')
hora=$(date -u -d '-6 hours' '+%H' 2>/dev/null || date '+%H')
hhmm=$((10#$(date -u -d '-6 hours' '+%H%M' 2>/dev/null || date '+%H%M')))

echo "[Contexto de sesion - ecosistema Clave, $hoy ${hora}h GT]"

rama=$(git branch --show-current 2>/dev/null)
sucios=$(git status --porcelain 2>/dev/null | grep -c . || true)

# Traer lo que hizo el turno de noche (u otra sesión en la nube). Sin red, se sigue.
if timeout 20 git fetch -q origin 2>/dev/null; then
    if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
        detras=$(git rev-list --count 'HEAD..@{u}' 2>/dev/null || echo 0)
        if [ "${detras:-0}" -gt 0 ]; then
            if [ "$sucios" -eq 0 ] && git pull -q --rebase 2>/dev/null; then
                echo "- El remoto tenia $detras commits nuevos (turno de noche u otra sesion): ya se trajeron con pull --rebase."
                git log --format='    %h %s' -n "$detras" 2>/dev/null | head -10
            else
                echo "- ATENCION: el remoto tiene $detras commits nuevos y el arbol tiene cambios sin commitear. Antes de commitear: git stash && git pull --rebase && git stash pop."
            fi
        fi
    fi
    # Solo las que tienen commits que la principal no tiene: las ya integradas siguen en GitHub pero no esperan nada
    # (2026-10-19: Admin mostraba como pendiente la del 15, unida el 17 por PR #1).
    principal=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || echo "origin/$rama")
    # En un clon superficial (la nube) una rama ya unida parece sin unir: falta el ancestro común (E50).
    if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = "true" ]; then
        git branch -r --list 'origin/noche/*' 2>/dev/null | grep -q . \
            && echo "- Clon superficial: no se cuentan las ramas noche/* sin integrar (E50). Para contarlas: git fetch --unshallow."
    else
        nocturnas=$(git branch -r --list 'origin/noche/*' --no-merged "$principal" 2>/dev/null | sed 's/^ *//' | tr '\n' ' ')
        [ -n "$nocturnas" ] && echo "- Ramas del turno de noche sin integrar (las integra el reporte de la manana; si siguen, hubo conflicto): $nocturnas"
    fi
fi

if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
    sin_push=$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)
    [ "${sin_push:-0}" -gt 0 ] && echo "- Hay $sin_push commits sin pushear: git push."
fi
[ "$sucios" -gt 0 ] && echo "- Hay $sucios archivos sin commitear de una sesion anterior: revisalos antes de empezar."

archivo=$(git ls-files | grep -iE '(^|/)CURRENT_STATUS\.md$' | head -1)
if [ -n "$archivo" ]; then
    firma=$(grep -oE 'actualizaci[^0-9]*[0-9]{4}-[0-9]{2}-[0-9]{2}' "$archivo" 2>/dev/null | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)
    echo "- Handoff ($archivo) firmado el ${firma:-?}. Leelo antes de trabajar; al cerrar se REEMPLAZA el pie (E22)."
fi
# Estructura del handoff (2026-10-17): solo las 7 secciones de la plantilla; lo demás va a su documento.
# «Ú» ocupa dos bytes fuera de una configuración UTF-8 (la nube): por eso `.{1,2}ltima` y no `.ltima`.
if [ -n "$archivo" ]; then
    extra=$(grep -E '^## ' "$archivo" | sed 's/^## //' \
        | grep -viE '^(Sprint activo|Plan de referencia|.{1,2}ltima tarea completada|Siguiente tarea|Bloqueadores|Prompt de reanudaci|Modelo sugerido)' \
        | head -6 | tr '\n' ';' | sed 's/;$//; s/;/; /g')
    [ -n "$extra" ] && echo "- $archivo tiene secciones fuera de la plantilla: $extra. Antes de cerrar, llevalas a su documento (PLANTILLA_HANDOFF: backlog a docs/PENDIENTES.md, historial a CHANGELOG.md, contexto a docs/)."
fi
# Retroalimentación (2026-10-17, E37): las notas de los repos «para Clave-Ecosistema» llegan solas al ecosistema.
if [ -f plantillas/bloque_handoff.md ]; then
    for m in ../*/docs/misiones/*.md ../*/docs/misiones/ecosistema/*.md; do
        [ -f "$m" ] || continue
        grep -qiE 'Para:\*\* *`?Clave-Ecosistema|para `Clave-Ecosistema`' "$m" && grep -qiE 'Estado:\*\* *abierta' "$m" \
            && echo "- PARA EL ECOSISTEMA, abierta: $m (leela, resolvela y marcala hecha en ese repo)."
    done
fi
# Buzon de entrada (A4, E34; buzon/ desde 2026-10-19, ESTRUCTURA.md): lo que Gerencia deja se procesa al empezar.
entrada=""
for c in buzon/entrada referencias Referencias; do [ -d "$c" ] && { entrada="$c"; break; }; done
if [ -n "$entrada" ]; then
    nuevos=$(find "$entrada" -mindepth 1 -maxdepth 1 ! -iname 'LEEME.md' ! -iname 'procesados' 2>/dev/null | wc -l)
    [ "${nuevos:-0}" -gt 0 ] && echo "- BUZON: $nuevos archivos o carpetas sin procesar en $entrada/. Destilalos, llevalos a su lugar y deja el original en $entrada/procesados/ con su fila en el LEEME. Nunca borres archivos ni la carpeta."
fi
[ -f .claude/gerencia.md ] && echo "- Como trabajar con Gerencia: lee .claude/gerencia.md (se carga sola desde CLAUDE.md). REGLAS si Gerencia tiene que hacer algo a mano: 1) primero ejecuta el agente lo que pueda; 2) lo hecho separado de lo que falta; 3) tabla con UNA FILA POR ELEMENTO A CREAR O CONFIGURAR y UNA COLUMNA POR CAMPO DEL FORMULARIO, nunca 'Campo | Que poner'; 4) instrucciones completas por paso y por caso EN EL CHAT, no 'ver el archivo'; 5) sin secretos. Del ejemplo de gerencia.md copia solo la forma de la tabla; adapta los campos y verifica los datos. Preguntas con opciones -> componente; aprobar es explicito."
[ -f NOCHE.md ] && echo "- NOCHE.md existe: es la cola que aprobo el ecosistema para el turno de noche. No la edites de dia."

# Corte de la noche: a las 23:45 las sesiones tienen que estar cerradas con handoff.
# En la nube (la propia rutina nocturna) no aplica.
if [ -n "${CLAUDE_CODE_REMOTE:-}" ]; then
    :
elif [ "$hhmm" -ge 2230 ] && [ "$hhmm" -lt 2345 ]; then
    echo "- CORTE 23:45: el turno de noche empieza a las 00:00. Cerra con handoff, commit y push antes de las 23:45. La cuota que uses ahora la hereda la noche: se adapta sola (E43)."
elif [ "$hhmm" -ge 2345 ] || [ "$hhmm" -lt 600 ]; then
    echo "- HORARIO DEL TURNO DE NOCHE (23:45-06:00): si esta es una sesion humana, puede chocar con la rutina. Cerrala con handoff cuanto antes."
fi
exit 0
