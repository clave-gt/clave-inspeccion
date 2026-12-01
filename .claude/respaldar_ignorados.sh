#!/usr/bin/env bash
#
# Respaldo al Drive de lo que git ignora y no se regenera (buzon/, privado/, data/, bases, respaldos/).
#
# POR QUÉ
#   Los repos se trabajan en disco local y su respaldo de código es GitHub (decisión de Gerencia del
#   2026-11-26, E100). Lo que git ignora no llega a GitHub: sin esto vive en una sola computadora.
#   Lo llama verificar_handoff.sh en cada parada, en segundo plano, y corre como mucho una vez por hora.
#
# QUÉ HACE
#   Copia de la carpeta del repo a <raíz del Drive>/<repo>/ los archivos ignorados nuevos o más nuevos.
#   Solo en ese sentido y sin borrar nada en el destino: si algo se borra acá por error, allá sigue.
#   Incluye los submódulos. No toca git ni el árbol de trabajo.
#
# QUÉ NO COPIA
#   Secretos (.env, client_secret, cuentas de servicio, llaves): viven en Bitwarden, nunca en el Drive
#   compartido (conocimiento/CREDENCIALES.md). Tampoco lo regenerable (node_modules, .venv, cachés).
#
# LÍMITES
#   El filtro de secretos es por NOMBRE (no lee contenidos): un secreto guardado en un archivo de nombre inocente
#   se copiaría. Los secretos van a Bitwarden, no a archivos sueltos del repo.
#   Una base SQLite abierta se copia como archivo común y la copia puede quedar inconsistente: el respaldo fiable
#   de una base es el que hace su propio comando (Cartera: python -m db.respaldar -> respaldos/, que sí se copia).
#
# DÓNDE
#   CLAVE_RESPALDO_DRIVE, o «I:\Shared drives\Dev_IA_Tech\Claude» visto desde Git Bash. Si la carpeta no
#   existe (la nube, otra computadora, Drive sin montar) termina sin hacer nada y sin error.
#
#   bash .claude/respaldar_ignorados.sh            # respeta la pausa de una hora
#   bash .claude/respaldar_ignorados.sh --ahora    # corre ya (solo lo modificado desde el último) y dice qué copió
#   bash .claude/respaldar_ignorados.sh --todo     # corre ya y compara todo contra el destino
#   bash .claude/respaldar_ignorados.sh --simular  # lista lo que copiaría, sin copiar
#
set -u

modo="${1:-}"
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
raiz=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$raiz" || exit 0

destino_raiz="${CLAVE_RESPALDO_DRIVE:-/i/Shared drives/Dev_IA_Tech/Claude}"
if [ ! -d "$destino_raiz" ]; then
    [ -n "$modo" ] && echo "Sin respaldo: no existe $destino_raiz (Drive sin montar u otra computadora)."
    exit 0
fi
# Nunca respaldar sobre sí mismo (un clon abierto dentro de la carpeta del Drive).
case "$raiz/" in "$destino_raiz"/*) exit 0 ;; esac

marca="$(git rev-parse --absolute-git-dir 2>/dev/null)/clave-respaldo-ultimo"
if [ -z "$modo" ] && [ -f "$marca" ]; then
    ultimo=$(head -1 "$marca" 2>/dev/null | tr -cd '0-9')
    [ -n "$ultimo" ] && [ $(( $(date +%s) - ultimo )) -lt 3600 ] && exit 0
fi

repo=$(basename "$raiz")
destino="$destino_raiz/$repo"

# Componentes de ruta que no se copian: regenerables y estado de herramientas.
regenerable='(^|/)(node_modules|\.venv|venv|__pycache__|\.pytest_cache|\.ruff_cache|\.mypy_cache|\.astro|\.next|\.wrangler|\.turbo|\.codex|\.git|dist|build|coverage|logs)(/|$)|\.pyc$|\.log$|\.lock$|\.tsbuildinfo$|(^|/)next-env\.d\.ts$'
# Secretos: por nombre de archivo o de carpeta. Ante la duda, no se copia.
secreto='(^|/)\.env($|\.)|(^|/)\.local/secrets/|(^|/)\.cloudflare/|(^|/)\.clasprc|client_secret|service[-_]?account|credentials[^/]*\.json$|\.pem$|\.key$|\.p12$|\.pfx$|(^|/)id_(rsa|ed25519|ecdsa)|\.kdbx$|token|secret|passw|contrase|credencial|credential|api[-_]?key|(^|/)\.(npmrc|netrc|pypirc)$'

copiados=0; errores=0; omitidos_secreto=0

# Corrida incremental: solo lo modificado desde el último respaldo (la marca). Sin marca, o con --todo o
# --simular, compara todo contra el destino. Un archivo traído con fecha vieja lo recoge --todo.
nuevo=()
[ -f "$marca" ] && [ "$modo" != "--todo" ] && [ "$modo" != "--simular" ] && nuevo=(-newer "$marca")

listar_repo() {   # $1 = prefijo relativo a la raíz ("" o "sub/modulo/"); imprime rutas relativas separadas por NUL
    local pre="$1" entrada
    # --directory colapsa una carpeta ignorada entera en una sola entrada (termina en "/").
    while IFS= read -r -d '' entrada; do
        case "$entrada" in
            node_modules/|.venv/|venv/|__pycache__/|.git/|*/node_modules/|*/.venv/|*/venv/|*/__pycache__/) ;;
            */) ( cd "$raiz" && find "$pre${entrada%/}" \( -name node_modules -o -name .venv -o -name venv -o -name __pycache__ -o -name .git \) -prune -o -type f "${nuevo[@]}" -print0 2>/dev/null ) ;;
            *)  ( cd "$raiz" && find "$pre$entrada" -maxdepth 0 -type f "${nuevo[@]}" -print0 2>/dev/null ) ;;
        esac
    done < <(git -C "$raiz/$pre" ls-files -z --others --ignored --exclude-standard --directory 2>/dev/null)
}

lista=$(mktemp 2>/dev/null) || exit 0
trap 'rm -f "$lista" "$lista.ok"' EXIT
{
    listar_repo ""
    while IFS= read -r sub; do
        [ -n "$sub" ] && [ -d "$raiz/$sub" ] && listar_repo "$sub/"
    done < <(git submodule foreach --quiet --recursive 'printf "%s\n" "$displaypath"' 2>/dev/null)
} | grep -zvE "$regenerable" > "$lista" 2>/dev/null

# Los filtros corren una vez sobre la lista entera, no por archivo (un grep por archivo tardaba minutos en BI).
omitidos_secreto=$(grep -zciE "$secreto" "$lista" 2>/dev/null || true); omitidos_secreto=${omitidos_secreto:-0}
grep -zviE "$secreto" "$lista" > "$lista.ok" 2>/dev/null

while IFS= read -r -d '' rel; do
    src="$raiz/$rel"; dst="$destino/$rel"
    if [ ! -e "$dst" ] || [ "$src" -nt "$dst" ]; then
        if [ "$modo" = "--simular" ]; then echo "  copiaría: $rel"; copiados=$((copiados + 1)); continue; fi
        mkdir -p "$(dirname "$dst")" 2>/dev/null
        # A un temporal y después mv: una copia cortada no deja un destino a medias con fecha más nueva que el origen.
        if cp -p "$src" "$dst.parcial" 2>/dev/null && mv -f "$dst.parcial" "$dst" 2>/dev/null; then copiados=$((copiados + 1)); else rm -f "$dst.parcial" 2>/dev/null; errores=$((errores + 1)); fi
    fi
done < "$lista.ok"

# La marca avanza solo si no hubo errores: si una copia falló, la corrida siguiente la vuelve a ver (-newer).
if [ "$modo" != "--simular" ] && [ "$errores" -eq 0 ]; then
    printf '%s\n%s copiados=%s errores=%s secretos_omitidos=%s destino=%s\n' \
        "$(date +%s)" "$(date '+%Y-%m-%d %H:%M')" "$copiados" "$errores" "$omitidos_secreto" "$destino" > "$marca" 2>/dev/null
fi
[ -n "$modo" ] && echo "Respaldo de $repo -> $destino: $copiados archivos, $errores errores, $omitidos_secreto secretos omitidos."
exit 0
