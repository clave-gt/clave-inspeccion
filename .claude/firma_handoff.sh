#!/usr/bin/env bash
#
# La hora de la firma del handoff la escribe un comando, no el agente (#30; E20, E42).
# Copia canónica: clave-ecosistema/plantillas/firma_handoff.sh → .claude/firma_handoff.sh de cada repo.
#
#   bash .claude/firma_handoff.sh "<agente> — <qué se hizo>"
#       Reemplaza la firma de CURRENT_STATUS.md por una con la fecha y hora de Guatemala leídas del sistema.
#   bash .claude/firma_handoff.sh --verificar
#       Compara la firma del último commit que tocó CURRENT_STATUS.md con la hora de ese commit.
#       Sale con 1 si la firma no tiene HH:MM o se aparta más de 10 minutos (las dos fallas del 19-10, E42).
#
# Guatemala es UTC-6 todo el año. Los patrones son solo ASCII ("actualizaci"): fuera de una configuración
# regional UTF-8, grep y sed comparan por bytes y una «ó» los rompe (ver verificar_handoff.sh).
set -u
export LC_ALL=C

archivo=$(git ls-files | grep -iE '(^|/)CURRENT_STATUS\.md$' | head -1)
[ -n "$archivo" ] || { echo "No hay CURRENT_STATUS.md versionado." >&2; exit 2; }
patron='^\*[^*]*actualizaci[^:]*: *[0-9]{4}-[0-9]{2}-[0-9]{2}'

if [ "${1:-}" = "--verificar" ]; then
    commit=$(git log -1 --format=%H -- "$archivo")
    [ -n "$commit" ] || { echo "CURRENT_STATUS.md sin commits." >&2; exit 2; }
    linea=$(git show "$commit:$archivo" | grep -E "$patron" | tail -1)
    firma=$(printf '%s' "$linea" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}' | head -1)
    if [ -z "$firma" ]; then
        echo "FIRMA SIN HORA en ${commit:0:7}: $linea" >&2
        echo "Corregila con: bash .claude/firma_handoff.sh \"<agente> — <qué se hizo>\"" >&2
        exit 1
    fi
    t_commit=$(git show -s --format=%ct "$commit")
    t_firma=$(date -u -d "$firma +0000" +%s 2>/dev/null) || { echo "Firma ilegible: $firma" >&2; exit 2; }
    t_firma=$((t_firma + 21600))            # la firma está en hora de Guatemala (UTC-6)
    dif=$(( t_commit - t_firma )); [ "$dif" -lt 0 ] && dif=$(( -dif ))
    hora_commit=$(date -u -d "@$((t_commit - 21600))" '+%Y-%m-%d %H:%M')
    if [ "$dif" -gt 600 ]; then
        echo "FIRMA FUERA DE HORA en ${commit:0:7}: dice $firma, el commit es de $hora_commit GT ($((dif / 60)) min)." >&2
        echo "Corregila con: bash .claude/firma_handoff.sh \"<agente> — <qué se hizo>\"" >&2
        exit 1
    fi
    echo "Firma al día: $firma (commit ${commit:0:7} de $hora_commit GT)."
    exit 0
fi

texto="${1:-}"
[ -n "$texto" ] || { echo "Uso: bash .claude/firma_handoff.sh \"<agente> — <qué se hizo>\" | --verificar" >&2; exit 2; }
n=$(grep -cE "$patron" "$archivo" || true)
if [ "${n:-0}" -ne 1 ]; then
    echo "$archivo tiene $n firmas; tiene que tener exactamente una (el pie se reemplaza, E22)." >&2
    exit 1
fi
ahora=$(date -u -d '-6 hours' '+%Y-%m-%d %H:%M')
texto=${texto%.}
nueva="*Última actualización: $ahora CST · $texto.*"
tmp=$(mktemp)
# Sin intervalos {4} en awk (mawk no los entiende) y conservando el CRLF si la línea lo tenía.
NUEVA="$nueva" awk 'BEGIN { nueva = ENVIRON["NUEVA"] } /^\*[^*]*actualizaci[^:]*: *[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/ {
        cr = (substr($0, length($0)) == "\r") ? "\r" : ""; print nueva cr; next } { print }' "$archivo" > "$tmp" \
    && cat "$tmp" > "$archivo" \
    || { rm -f "$tmp"; echo "No se pudo escribir la firma en $archivo." >&2; exit 1; }
rm -f "$tmp"
echo "Firma escrita: $ahora CST."
