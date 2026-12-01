#!/usr/bin/env bash
#
# Revisión de Codex (solo lectura) del cambio preparado (`git add`), antes de commitearlo.
# Regla de revisión cruzada (Gerencia, 2026-10-28, `.claude/gerencia.md`): Claude u otro autor muestra el cambio a
# Codex. Si Codex es el autor, no se revisa a sí mismo salvo que se fuerce con CLAVE_FORZAR_REVISION_CODEX=1.
#
# Guarda la respuesta en `.codex/revisiones/<huella>.md`. La huella es `git write-tree`: el árbol exacto que se va a
# commitear, sin depender de cómo se muestre el diff (finales de línea, colores). Cualquier cambio posterior a la
# revisión, una corrección incluida, cambia la huella y obliga a revisar de nuevo. `.githooks/pre-commit` no deja
# commitear sin la revisión de esa huella.
#
# Tope de pasadas (E58, E81; #80, 2026-11-16). Un cambio es lo que se prepara sobre el mismo HEAD. La primera pasada ve
# el diff completo y la segunda solo las correcciones (del árbol revisado al actual), con los hallazgos anteriores.
# Pasadas dos, no se llama a Codex: la huella nueva recibe la constancia «TOPE E58» y el commit sigue. Lo menor va a
# PENDIENTES.md. La tercera pasada solo con orden de Gerencia: CLAVE_TERCERA_PASADA=1. Correrlo de nuevo sobre la misma
# huella ya revisada no gasta otra pasada.
#
# Uso:  git add <rutas>  &&  bash .claude/codex_revisar.sh ["qué mirar en especial"]
#       REVISION_EXCLUIR=$'ruta 1\nruta 2' bash .claude/codex_revisar.sh   → una ruta preparada por línea, literal
#       (espacios y comodines incluidos): no se le muestran a Codex (datos personales, que nunca le llegan). El resto
#       sí pasa y la constancia queda como parcial. CODEX_EXCLUIR sigue valiendo. Una ruta que no coincide corta sin enviar.
# El prompt va por stdin desde un archivo (E63): como argumento, Windows lo rechaza pasados los 32 KB, y con un stdin
# heredado y abierto `codex exec` espera sin consumir hasta vencer el tiempo.
# Lo que dice Codex es 🟡 hasta verificarlo: corregí lo que verifiques, `git add` de nuevo y volvé a correr esto.
# Si Codex falla o no tiene sesión, queda una constancia «SIN REVISIÓN» con el motivo y el commit sigue (E47), pero
# `.githooks/commit-msg` exige que el mensaje del commit diga «SIN REVISIÓN DE CODEX»: queda en la historia.

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

git diff --cached --quiet && { echo "No hay nada preparado (git add)." >&2; exit 1; }

if { [ -n "${CODEX_SESSION_ID:-}" ] || [ -n "${CODEX_THREAD_ID:-}" ]; } \
   && [ "${CLAVE_FORZAR_REVISION_CODEX:-0}" != "1" ]; then
    echo "Revisión omitida: Codex es el autor de esta sesión; no se aplica a sí mismo."
    echo "Para forzarla: CLAVE_FORZAR_REVISION_CODEX=1 bash .claude/codex_revisar.sh"
    exit 0
fi

huella=$(git write-tree)
dir=.codex/revisiones
mkdir -p "$dir"
salida="$dir/$huella.md"
exclusiones="${REVISION_EXCLUIR:-${CODEX_EXCLUIR:-}}"
exclusiones_resumen=$(printf '%s' "$exclusiones" | tr '\r\n' ',' | sed 's/,,*/,/g; s/^,//; s/,$//')

cabeza=$(git rev-parse -q --verify HEAD || echo inicial)
registro="$dir/pasadas-$cabeza"
pasadas=0; previa=""
if [ -s "$registro" ]; then
    pasadas=$(grep -c . "$registro" || true); previa=$(tail -1 "$registro")
fi
if [ "$previa" = "$huella" ] && [ -s "$salida" ]; then
    cat "$salida"; exit 0      # el mismo árbol ya pasó: no se gasta otra pasada
fi
# Si alguna pasada de este cambio fue parcial, lo que siga también lo es: la segunda no vuelve a mostrar lo excluido.
parcial_previa=""
if [ -s "$registro" ]; then
    while IFS= read -r h; do
        if grep -q '^SIN REVISIÓN: revisión parcial' "$dir/$h.md" 2>/dev/null; then parcial_previa=1; fi
    done < "$registro"
fi
[ -n "$parcial_previa" ] && [ -z "$exclusiones_resumen" ] && exclusiones_resumen="heredadas de una pasada anterior"
tope=2; [ "${CLAVE_TERCERA_PASADA:-0}" = "1" ] && tope=3
if [ "$pasadas" -ge "$tope" ]; then
    # El tope cubre solo correcciones: una ruta que ninguna pasada vio (fuera del cambio de la primera) obliga a revisar.
    primera=$(head -1 "$registro")
    cabeza_arbol=$(git rev-parse -q --verify HEAD^{tree} || git hash-object -t tree /dev/null)
    nuevas=$(comm -13 <(git diff --name-only "$cabeza_arbol" "$primera" | sort) <(git diff --name-only "$previa" "$huella" | sort))
    if [ -z "$nuevas" ]; then
        { echo "<!-- huella $huella · $(date '+%Y-%m-%d %H:%M') -->"
          [ -n "$parcial_previa" ] && echo "SIN REVISIÓN: revisión parcial; rutas excluidas en una pasada anterior (E47)."
          echo "TOPE E58: $pasadas pasadas de Codex sobre este cambio (la última, huella ${previa:0:12}); las correcciones posteriores no pasan por Codex. Lo menor va a PENDIENTES.md (E81)."; } > "$salida"
        cat "$salida" >&2
        exit 0
    fi
    echo "Tope de pasadas, pero hay rutas que ninguna pasada vio: $(printf '%s' "$nuevas" | tr '\n' ' '). Se revisan." >&2
fi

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

constancia() {  # sin Codex se sigue, pero queda escrito por qué (la regla lo pide en el resumen)
    { echo "<!-- huella $huella · $(date '+%Y-%m-%d %H:%M') -->"; echo "SIN REVISIÓN: $1 (E47)."; } > "$salida"
    echo "SIN REVISIÓN: $1. Se sigue sin Codex (E47): decilo en el resumen." >&2
    exit 0
}
command -v codex >/dev/null || constancia "Codex no está instalado en esta máquina"
# Desde un submódulo, la raíz común se cuenta desde el repo padre: una sola pausa por cuota (BI M05).
raiz_repo=$(git rev-parse --show-superproject-working-tree 2>/dev/null)
[ -n "$raiz_repo" ] || raiz_repo=$(git rev-parse --show-toplevel)
cooldown="$(dirname "$raiz_repo")/.clave-codex-review-cooldown"
ahora=$(date +%s)
if [ -f "$cooldown" ] && [ "${CLAVE_FORZAR_REVISION_CODEX:-0}" != "1" ]; then
    vence=$(head -1 "$cooldown" 2>/dev/null || echo 0)
    if [[ "$vence" =~ ^[0-9]+$ ]] && [ "$vence" -gt "$ahora" ]; then
        constancia "Codex está en pausa local por un fallo ya detectado; no se reintenta en cada repo"
    fi
    rm -f "$cooldown"
fi

prompt_tmp="$salida.prompt.tmp"
trap 'rm -f "$prompt_tmp" "$salida.tmp" "$salida.stderr.tmp"' EXIT HUP INT TERM
# El diff sale del mismo árbol de la huella: si el índice cambia mientras tanto, no se aprueba lo que Codex no vio.
base=$(git rev-parse -q --verify HEAD^{tree} || git hash-object -t tree /dev/null)
anteriores=""
if [ "$pasadas" -ge 1 ] && git cat-file -e "$previa" 2>/dev/null; then
    base=$previa           # segunda pasada: solo las correcciones
    [ -s "$dir/$previa.md" ] && anteriores=$(sed '1d' "$dir/$previa.md")
fi
diff=$(git diff --no-color "$base" "$huella" -- . "${excluir[@]}")

# No se transmiten archivos de credenciales con nombre conocido ni firmas inequívocas de secretos. No es exhaustivo:
# lo que no coincida se excluye con REVISION_EXCLUIR.
ruta_sensible=$(git diff --cached --name-only -- "${excluir[@]}" | grep -iE '(^|/)(\.env($|\.)|credentials?\.|secrets?\.|id_rsa|id_ed25519|\.npmrc$|\.netrc$|\.pgpass$|service[-_]?account|client[-_]?secret|oauth[-_]?client)|\.(pem|p12|pfx|key)$' | head -1 || true)
[ -z "$ruta_sensible" ] || constancia "diff no enviado: ruta sensible detectada ($ruta_sensible)"
secreto_probable=$(printf '%s\n' "$diff" | grep -iE 'BEGIN [A-Z ]*PRIVATE KEY|(^|[^A-Za-z0-9])(gh[pousr]_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|Bearer [A-Za-z0-9._-]{20,})' | head -1 || true)
[ -z "$secreto_probable" ] || constancia "diff no enviado: valor con apariencia inequívoca de secreto detectado"

foco="${1:-}"
prompt="Sos revisor de solo lectura. No escribas nada. Revisá este cambio preparado para commit (git diff --cached) del repo $(basename "$PWD").
Buscá bugs, contradicciones con las reglas del repo (CLAUDE.md y .claude/gerencia.md), afirmaciones sin evidencia y datos que no coincidan con el repo.
${foco:+Mirá en especial: $foco.}
${exclusiones_resumen:+No se te muestran (datos personales): $exclusiones_resumen. No los leas.}
${anteriores:+Esta es la pasada $((pasadas + 1)) y la última (tope de E58): el diff muestra SOLO las correcciones hechas después de la pasada anterior. Verificá que resuelven estos hallazgos y que no introducen errores nuevos. No repitas la revisión completa ni sumes matices de redacción:
$anteriores
}
Respondé en máximo 8 viñetas con archivo:línea, distinguiendo lo verificado (lo comprobaste) de lo inferido. Si no encontrás nada, decí \"Sin hallazgos\" y qué revisaste.

$diff"

printf '%s' "$prompt" > "$prompt_tmp"
estado=0
timeout 300 codex exec --sandbox read-only -o "$salida.tmp" - < "$prompt_tmp" >/dev/null 2> "$salida.stderr.tmp" || estado=$?
if [ "$estado" -ne 0 ]; then
    # stderr repite el prompt y el diff: el motivo sale solo de líneas de error ancladas, nunca del cuerpo del diff.
    detalle=$(grep -E '^(ERROR|Error|error|fatal)[: ]' "$salida.stderr.tmp" 2>/dev/null | head -1 | tr '\r\n' ' ' | cut -c1-200 || true)
    [ "$estado" -ne 124 ] || detalle="venció el tiempo de 300 s"
    if [ "$estado" -ne 124 ] && grep -qiE '^((error|fatal):? *)?(you.ve hit your .*limit|usage limit|session limit|weekly limit|rate.?limit|quota .*exceeded)|^(error|fatal):? .*resets ' "$salida.stderr.tmp" 2>/dev/null; then
        # La pausa dura hasta la hora que da Codex («try again at 1:07 PM», E81); sin hora, 6 h. Solo de líneas de error.
        hasta=$(grep -E '^(ERROR|Error|error)' "$salida.stderr.tmp" 2>/dev/null | grep -oiE 'try again at ([A-Za-z]{3,9} [0-9]{1,2}(st|nd|rd|th)?, [0-9]{4} )?[0-9]{1,2}:[0-9]{2} ?[AP]M' | head -1 | sed -E 's/^[Tt]ry again at //; s/([0-9])(st|nd|rd|th),/\1,/' || true)
        vence=$((ahora + 21600))
        case "$hasta" in
            *,*) t=$(date -d "$hasta" +%s 2>/dev/null || true) ;;        # con fecha: «Nov 8, 2026 1:57 AM»
            ?*)  t=$(date -d "today $hasta" +%s 2>/dev/null || true)       # solo hora: hoy, o mañana si ya pasó
                 [ -z "$t" ] || [ "$t" -gt "$ahora" ] || t=$((t + 86400)) ;;
            *)   t="" ;;
        esac
        [ -n "$t" ] && [ "$t" -gt "$ahora" ] && vence=$t
        echo "$vence" > "$cooldown"
    fi
    constancia "Codex falló (exit $estado)${detalle:+: $detalle}"
fi
grep -q '[^[:space:]]' "$salida.tmp" 2>/dev/null || constancia "Codex devolvió una respuesta vacía"
if [ -n "$exclusiones_resumen" ]; then
    { echo "<!-- huella $huella · exclusiones: $exclusiones_resumen · $(date '+%Y-%m-%d %H:%M') -->"; echo "SIN REVISIÓN: revisión parcial; rutas excluidas: $exclusiones_resumen (E47)."; cat "$salida.tmp"; } > "$salida"
else
    { echo "<!-- huella $huella · $(date '+%Y-%m-%d %H:%M') -->"; cat "$salida.tmp"; } > "$salida"
fi
echo "$huella" >> "$registro"
cat "$salida"
