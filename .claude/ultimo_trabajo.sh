#!/usr/bin/env bash
# Último commit de trabajo del día en este repo (para decidir si hace falta un handoff forzado).
# Copia canónica: clave-ecosistema/plantillas/ultimo_trabajo.sh, propagada a .claude/ por scripts/propagar_hook.ps1.
#
# Uso: bash .claude/ultimo_trabajo.sh [<desde>]   → imprime el hash, o nada si no hay trabajo.
#
# No cuenta como trabajo:
#   - lo que solo toca NOCHE.md, .claude/ o docs/conocimiento/_memorias_locales/ (los escribe la noche o el ecosistema);
#   - los merges y lo que traen las ramas noche/* (--first-parent --no-merges, E35);
#   - un commit del ecosistema (mensaje con «Clave-Ecosistema», «chore(ecosistema)» o «chore(buzon)») **solo si
#     además toca únicamente archivos de norma**: .claude/, .githooks/, NOCHE.md, CLAUDE.md, buzon/entrada/LEEME.md,
#     buzon/salida/LEEME.md. Si toca cualquier otra cosa (una misión despachada, por ejemplo), cuenta (E38, E43).
set -euo pipefail
desde="${1:-HEAD}"
marca='Clave-Ecosistema|^chore\((ecosistema|buzon)\)'
norma='^(\.claude/|\.githooks/|NOCHE\.md$|CLAUDE\.md$|buzon/(entrada|salida)/LEEME\.md$|docs/conocimiento/_memorias_locales/)'
for c in $(git log --first-parent --no-merges --format=%H "$desde" -- . ':!NOCHE.md' ':!.claude' ':!docs/conocimiento/_memorias_locales'); do
    if git log -1 --format=%B "$c" | grep -q -E "$marca" \
        && [ -z "$(git diff-tree --no-commit-id --name-only -r "$c" | grep -v -E "$norma" || true)" ]; then
        continue  # norma propagada por el ecosistema: no es trabajo del día
    fi
    echo "$c"
    exit 0
done
