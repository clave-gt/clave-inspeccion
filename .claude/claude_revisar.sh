#!/usr/bin/env bash
# Revisión cruzada de Claude, solo lectura, para cambios de riesgo escritos desde una sesión Codex.
# No es gate de disponibilidad: si Claude falta, falla o no tiene cuota, deja constancia y el commit continúa.

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

git diff --cached --quiet && { echo "No hay nada preparado (git add)." >&2; exit 1; }

if { [ -z "${CODEX_SESSION_ID:-}${CODEX_THREAD_ID:-}" ] \
     || [ -n "${CLAUDECODE:-}${CLAUDE_PROJECT_DIR:-}" ]; } \
   && [ "${CLAVE_FORZAR_REVISION_CLAUDE:-0}" != "1" ]; then
    echo "Revisión Claude omitida: esta sesión no se identifica como Codex."
    echo "Para forzarla: CLAVE_FORZAR_REVISION_CLAUDE=1 bash .claude/claude_revisar.sh"
    exit 0
fi

huella=$(git write-tree)
dir=.codex/revisiones
mkdir -p "$dir"
salida="$dir/$huella.claude.md"
exclusiones="${REVISION_EXCLUIR:-${CODEX_EXCLUIR:-}}"
exclusiones_resumen=$(printf '%s' "$exclusiones" | tr '\r\n' ',' | sed 's/,,*/,/g; s/^,//; s/,$//')

# Una exclusión que no coincide no excluye nada y el diff saldría completo: se corta antes de transmitir (E63).
excluir=()
preparadas=$(git diff --cached --name-only --no-renames -z | tr '\0' '\n')
while IFS= read -r ruta; do
    ruta=${ruta%$'\r'}
    [ -n "$ruta" ] || continue
    if ! grep -qxF -- "$ruta" <<< "$preparadas"; then
        echo "Exclusión inválida: «$ruta» no es una ruta preparada. Una ruta por línea, relativa a la raíz y con /. No se envió nada." >&2
        exit 2
    fi
    excluir+=(":(exclude,literal)$ruta")
done <<< "$exclusiones"

constancia() {
    { echo "<!-- huella $huella · revisor: Claude · exclusiones: ${exclusiones_resumen:-ninguna} · $(date '+%Y-%m-%d %H:%M') -->"; echo "SIN REVISIÓN DE CLAUDE: $1 (E57)."; } > "$salida"
    echo "SIN REVISIÓN DE CLAUDE: $1. El commit puede continuar; decilo en el resumen." >&2
    exit 0
}

command -v claude >/dev/null || constancia "Claude no está instalado en esta máquina"
# Desde un submódulo, la raíz común se cuenta desde el repo padre: una sola pausa por cuota (BI M05).
raiz_repo=$(git rev-parse --show-superproject-working-tree 2>/dev/null)
[ -n "$raiz_repo" ] || raiz_repo=$(git rev-parse --show-toplevel)
cooldown="$(dirname "$raiz_repo")/.clave-claude-review-cooldown"
ahora=$(date +%s)
if [ -f "$cooldown" ] && [ "${CLAVE_FORZAR_REVISION_CLAUDE:-0}" != "1" ]; then
    vence=$(head -1 "$cooldown" 2>/dev/null || echo 0)
    if [[ "$vence" =~ ^[0-9]+$ ]] && [ "$vence" -gt "$ahora" ]; then
        constancia "Claude está en pausa local por un límite ya detectado; no se reintenta en cada repo"
    fi
    rm -f "$cooldown"
fi

foco="${1:-}"

tmp="$salida.tmp"
errores="$salida.stderr.tmp"
prompt="$salida.prompt.tmp"
diff_filtrado="$salida.diff.tmp"
trap 'rm -f "$prompt" "$tmp" "$errores" "$diff_filtrado"' EXIT HUP INT TERM
git diff --cached -- "${excluir[@]}" > "$diff_filtrado"

# No se transmiten archivos de credenciales con nombre conocido ni firmas inequívocas de secretos. No es exhaustivo:
# lo que no coincida se excluye con REVISION_EXCLUIR.
ruta_sensible=$(git diff --cached --name-only -- "${excluir[@]}" | grep -iE '(^|/)(\.env($|\.)|credentials?\.|secrets?\.|id_rsa|id_ed25519|\.npmrc$|\.netrc$|\.pgpass$|service[-_]?account|client[-_]?secret|oauth[-_]?client)|\.(pem|p12|pfx|key)$' | head -1 || true)
[ -z "$ruta_sensible" ] || constancia "diff no enviado: ruta sensible detectada ($ruta_sensible)"
secreto_probable=$(grep -iE 'BEGIN [A-Z ]*PRIVATE KEY|(^|[^A-Za-z0-9])(gh[pousr]_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|Bearer [A-Za-z0-9._-]{20,})' "$diff_filtrado" | head -1 || true)
[ -z "$secreto_probable" ] || constancia "diff no enviado: valor con apariencia inequívoca de secreto detectado"
{
    echo "Actuá como revisor cruzado de solo lectura. El autor del cambio es Codex."
    echo "Revisá el diff preparado incluido abajo y respondé en español con máximo 8 viñetas."
    echo "Señalá cada hallazgo como archivo:línea, con severidad y evidencia. Buscá bugs, seguridad, pérdida de datos, contradicciones y afirmaciones sin evidencia."
    echo "No propongas ni realices ediciones. Si no hay hallazgos, decí 'Sin hallazgos' y resumí qué verificaste."
    [ -n "$foco" ] && echo "Foco adicional: $foco"
    echo
    echo "--- DIFF PREPARADO ---"
    cat "$diff_filtrado"
} > "$prompt"
estado=0
# Se omiten settings/herramientas del agente: Claude recibe el diff por stdin y no puede
# editar, ejecutar comandos ni quedar atrapado en el flujo interactivo del repositorio.
timeout 180 claude -p --setting-sources "" --tools "" --no-session-persistence < "$prompt" > "$tmp" 2> "$errores" || estado=$?
rm -f "$prompt"
if [ "$estado" -ne 0 ]; then
    detalle=$(head -1 "$errores" 2>/dev/null | tr '\r\n' ' ')
    [ -n "$detalle" ] || detalle=$(head -1 "$tmp" 2>/dev/null | tr '\r\n' ' ')
    if [ "$estado" -ne 124 ] && { \
       grep -qiE '^(you.ve hit your .*limit|usage limit|session limit|weekly limit|rate.?limit|quota .*exceeded|.*resets )' "$errores" 2>/dev/null \
       || grep -qiE '^you.ve hit your .*limit.*resets ' "$tmp" 2>/dev/null; }; then
        # La pausa dura hasta la hora que da Claude («resets 1pm», E81); sin hora, 6 h. Solo de la línea del límite.
        hasta=$(cat "$errores" "$tmp" 2>/dev/null | grep -iE '^(you.ve hit your|usage limit|session limit|weekly limit)' | grep -oiE 'resets [0-9]{1,2}(:[0-9]{2})? ?[ap]m' | head -1 | sed -E 's/^[Rr]esets //' || true)
        vence=$((ahora + 21600))
        if [ -n "$hasta" ] && t=$(date -d "today $hasta" +%s 2>/dev/null); then
            [ "$t" -gt "$ahora" ] || t=$((t + 86400))
            vence=$t
        fi
        echo "$vence" > "$cooldown"
    fi
    rm -f "$tmp" "$errores"
    constancia "Claude falló o venció el tiempo de 180 s (exit $estado)${detalle:+: $detalle}"
fi
if ! grep -q '[^[:space:]]' "$tmp"; then
    detalle=$(head -1 "$errores" 2>/dev/null | tr '\r\n' ' ')
    rm -f "$tmp" "$errores"
    constancia "Claude devolvió una respuesta vacía${detalle:+: $detalle}"
fi
if ! grep -qiE '^(- |\* |[0-9]+\. |Sin hallazgos)' "$tmp"; then
    detalle=$(head -1 "$tmp" | tr '\r\n' ' ')
    rm -f "$tmp" "$errores"
    constancia "Claude devolvió una salida no reconocida${detalle:+: $detalle}"
fi

if [ -n "$exclusiones_resumen" ]; then
    { echo "<!-- huella $huella · revisor: Claude · exclusiones: $exclusiones_resumen · $(date '+%Y-%m-%d %H:%M') -->"; echo "SIN REVISIÓN DE CLAUDE: revisión parcial; rutas excluidas: $exclusiones_resumen (E57)."; cat "$tmp"; } > "$salida"
else
    { echo "<!-- huella $huella · revisor: Claude · exclusiones: ninguna · $(date '+%Y-%m-%d %H:%M') -->"; cat "$tmp"; } > "$salida"
fi
rm -f "$tmp" "$errores"
cat "$salida"
