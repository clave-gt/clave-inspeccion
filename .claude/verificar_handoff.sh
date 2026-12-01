#!/usr/bin/env bash
#
# Verificación del protocolo de handoff. Se ejecuta al cerrar una sesión.
#
# QUÉ EXIGE
#   BLOQUEA si hay trabajo sin commitear. Eso es lo único que se puede perder.
#   AVISA (sin bloquear) si CURRENT_STATUS.md no está firmado con la fecha de
#   hoy pero el árbol está limpio.
#   BLOQUEA UNA VEZ si una línea agregada hoy al handoff usa lenguaje de duda
#   sin nivel de evidencia (#36, Gerencia 2026-11-09).
#
# POR QUÉ ASÍ
#   La versión anterior bloqueaba solo si CURRENT_STATUS.md no estaba entre los
#   archivos modificados. Bastaba con abrir y editar el archivo para que la
#   sesión cerrara, aunque no se hubiera commiteado nada: así se acumularon 31
#   archivos sin commitear en tres proyectos.
#
#   Una versión más vieja bloqueaba ante cualquier archivo sucio, y se terminó
#   eliminando de Clave-Admin porque bloqueaba en cada turno cuando había deuda
#   acumulada. Por eso este hook trae salida de emergencia: nunca debe volverse
#   un muro que obligue a desactivarlo para siempre.
#
#   Y por eso, desde 2026-08-06, la firma vieja ya no bloquea. El hook corre en
#   CADA parada, no solo al cerrar la sesión: una sesión larga que cruzaba la
#   medianoche tenía que re-firmar el handoff a mitad de trabajo. Un guardia que
#   interrumpe cuando no hay peligro termina desactivado, y entonces no cuida
#   nada. Lo que protege el trabajo es el commit, no la firma.
#
# SALIDA DE EMERGENCIA
#   Crear el archivo .claude/omitir-handoff salta la verificación. Es para UNA
#   sesión y VENCE SOLO: al día siguiente se ignora y avisa. Borralo igual.
#   Si te encontrás creándolo seguido, el problema no
#   es el hook.
#
set -u

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || true

# Entrada del hook (JSON por stdin). Solo interesa stop_hook_active: es true cuando
# esta parada ya viene de un bloqueo de este mismo hook. Sirve para no encerrar al
# agente en un bucle si no logra arreglar lo que se le pide.
entrada=""
[ -t 0 ] || entrada=$(cat 2>/dev/null || true)
reintento=0
printf '%s' "$entrada" | grep -qE '"stop_hook_active" *: *true' && reintento=1

# Fuera de un repositorio no hay nada que verificar.
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

# Respaldo al Drive de lo que git ignora y no se regenera (E100, 2026-11-30). En segundo plano y como mucho
# una vez por hora: nunca demora ni bloquea la parada. Sin Drive montado (la nube) no hace nada.
if [ -f .claude/respaldar_ignorados.sh ]; then
    ( nohup bash .claude/respaldar_ignorados.sh >/dev/null 2>&1 & ) >/dev/null 2>&1
fi

# Guatemala es UTC-6 todo el año (no hay horario de verano).
hoy=$(date -u -d '-6 hours' '+%Y-%m-%d' 2>/dev/null || date '+%Y-%m-%d')

# Salida de emergencia, que VENCE SOLA (2026-10-12).
# Es para UNA sesión, pero en Clave-Admin quedó olvidada 11 días con el gate
# apagado, y en agosto pasó lo mismo. Si el archivo no es de hoy, se ignora y se
# avisa: el gate vuelve a funcionar aunque nadie se acuerde de borrarlo.
escape=".claude/omitir-handoff"
if [ -f "$escape" ]; then
    mtime=$(stat -c %Y "$escape" 2>/dev/null || echo 0)
    dia_escape=$(date -u -d "@$((mtime - 21600))" '+%Y-%m-%d' 2>/dev/null || echo "")
    if [ "$dia_escape" = "$hoy" ]; then
        exit 0
    fi
    printf 'AVISO: %s es del %s y ya vencio (vale solo el dia que se crea).\n' \
        "$escape" "${dia_escape:-?}" >&2
    printf 'Se ignora y el gate sigue activo. Borralo:  rm %s\n' "$escape" >&2
fi

# Ubicar el checkpoint. La ruta cambia según el proyecto: puede estar en la
# raíz, en orchestration/ o en referencias/orchestration/.
archivo=$(git ls-files | grep -iE '(^|/)CURRENT_STATUS\.md$' | head -1)
[ -z "$archivo" ] && exit 0

# La firma se ve así:
#   *Última actualización: 2026-08-04 17:45 CST por Claude Opus 5.*
#
# El patrón se ancla SOLO en texto ASCII ("actualizaci") y salta el resto con
# .* — a propósito. Una letra acentuada como "ó" ocupa dos bytes en UTF-8, y
# fuera de una configuración regional UTF-8 grep compara byte por byte: tanto
# "[óo]" como "." fallan en silencio contra ella. Este hook ya se rompió dos
# veces por eso.
firmado_hoy=0
if git show "HEAD:$archivo" 2>/dev/null \
   | grep -qE "actualizaci.*$hoy"; then
    firmado_hoy=1
fi

# --- PIE ÚNICO (2026-10-15, lección E22) ---
#
# El pie de CURRENT_STATUS.md (firma, "Parámetros usados" y Flair) se REEMPLAZA en
# cada cierre; no se apila. En Clave-Bot llegó a 9 firmas y 2 datos curiosos, dos
# veces: el archivo se volvió un CHANGELOG. La regla escrita en la plantilla y una
# memoria local no alcanzaron, así que lo mide el hook. Se mira el archivo en disco
# (no HEAD) porque el agente lo edita antes de parar. Patrones solo ASCII, por la
# misma razón que la firma (ver abajo).
n_firma=$(grep -cE '^\*([^*]*actualizaci[^:]*: *)?[0-9]{4}-[0-9]{2}-[0-9]{2}' "$archivo" 2>/dev/null || true)
# Firmas viejas pegadas dentro del mismo párrafo («… Firma anterior (2026-10-12 16:10 CST) — …»): no empiezan
# línea, así que el conteo de arriba no las veía. En Clave-Admin se juntaron 4, una por cada misión despachada
# desde el ecosistema (2026-10-17, E36).
n_ant=$(grep -oiE 'firma (anterior|previa) *\(' "$archivo" 2>/dev/null | wc -l | tr -d ' ')  # solo con su fecha: «Firma anterior (…»
n_firma=$(( ${n_firma:-0} + ${n_ant:-0} ))
n_param=$(grep -cE 'metros usados:\*\*' "$archivo" 2>/dev/null || true)
n_flair=$(grep -cE '^> *\* +\*\*' "$archivo" 2>/dev/null || true)
pie=""
if [ "${n_firma:-0}" -gt 1 ] || [ "${n_param:-0}" -gt 1 ] || [ "${n_flair:-0}" -gt 1 ]; then
    pie="El pie de $archivo se apilo: $n_firma firmas, $n_param lineas de Parametros usados y $n_flair elementos de Flair (debe ser 1, 1 y 1)."
    pie="$pie\n   El pie se REEMPLAZA entero en cada cierre; no es un CHANGELOG (lo viejo ya esta en git y en CHANGELOG.md)."
    pie="$pie\n   Deja una sola firma, una linea de Parametros usados y UN solo Flair (cita, dato curioso o pro tip)."
fi

sucios=$(git status --porcelain 2>/dev/null | grep -c . || true)

# Árbol limpio pero pie apilado: bloquea. Un aviso no serviría: con exit 0 el agente
# no ve el stderr (docs de hooks: "Claude never sees stderr from a hook that exits 0").
# Arreglarlo es una edición de segundos. En el reintento ya no bloquea (sin bucles).
if [ "$sucios" -eq 0 ] && [ -n "$pie" ] && [ "$reintento" -eq 0 ]; then
    printf '{"decision":"block","reason":"PROTOCOLO DE HANDOFF - %s\\n\\nArreglalo, commitea y pushea."}' "$pie"
    exit 0
fi

# --- QUÉ BLOQUEA Y QUÉ SOLO AVISA ---
#
# Bloquea SOLO si hay trabajo sin commitear. Eso es lo único que de verdad se
# puede perder: un archivo sin versionar existe en una sola computadora.
#
# La firma vieja con el árbol limpio NO bloquea, solo avisa. Razón: este hook
# corre en CADA parada, no solo al cerrar la sesión. Una sesión larga que cruza
# la medianoche tenía que re-firmar el handoff a mitad de trabajo, y eso es
# exactamente lo que hizo que se eliminara de Clave-Admin. Un guardia que
# interrumpe cuando no hay peligro termina desactivado, y entonces no cuida nada.
#
# Si el árbol está limpio, el trabajo ya está a salvo en git: el handoff se puede
# firmar en la última parada.
if [ "$sucios" -eq 0 ]; then
    # Commits sin pushear: avisa, no bloquea (2026-10-12). Clave-Cartera juntó 44
    # commits en 17 días sin que nada lo dijera: el árbol estaba limpio y el hook
    # solo miraba eso. No hace fetch (sería lento en cada parada): compara contra
    # lo último que se supo del remoto.
    if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
        sin_push=$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)
        # Desde 2026-10-15 (E23) bloquea UNA vez: el aviso por stderr con exit 0 no le
        # llega al agente, así que nunca pusheaba por él. Pushear está autorizado y
        # cuesta un comando. En el reintento (sin red, por ejemplo) ya no bloquea.
        if [ "${sin_push:-0}" -gt 0 ] && [ "$reintento" -eq 0 ]; then
            printf '{"decision":"block","reason":"PROTOCOLO DE HANDOFF - hay %s commits sin pushear. Un commit sin push existe en un solo disco (y en la nube se pierde al cerrar la sesion). Corre: git push"}' "$sin_push"
            exit 0
        fi
        if [ "${sin_push:-0}" -gt 0 ]; then
            printf 'AVISO: %s commits sin pushear. Un commit sin push existe en un solo disco.\n' \
                "$sin_push" >&2
            printf 'Corre:  git push\n' >&2
        fi
    else
        printf 'AVISO: la rama no tiene upstream; nada de lo commiteado llega al remoto.\n' >&2
    fi
    # --- DUDA SIN NIVEL (#36, decisión de Gerencia del 2026-11-09) ---
    # Una línea agregada HOY al handoff con lenguaje de duda («debería», «probablemente»…) tiene que llevar su
    # nivel completo y con color («🟡 Inferido», «🟠 **Hipótesis**»): ni el color solo ni la palabra sola («no
    # verificado») alcanzan (CLAUDE.md). Solo mira lo agregado hoy (no lo heredado). Bloquea UNA vez por cada
    # texto distinto: la huella del último aviso queda en .git (no ensucia el árbol), así que un bloqueo previo por
    # archivos sucios o sin push no lo saltea y el mismo texto no encierra al agente en un bucle.
    # Si interrumpe sin peligro, se ajusta la lista de palabras; no se apaga el hook (antecedente: Admin).
    # Solo literales y «.{1,2}» para letras acentuadas: con un locale no UTF-8, «[íi]» falla contra dos bytes.
    primero=$(git log --since="${hoy}T00:00:00-06:00" --format=%H -- "$archivo" 2>/dev/null | tail -1)
    if [ -n "$primero" ] && git rev-parse -q --verify "$primero^" >/dev/null 2>&1; then
        # LC_ALL=C: en Git Bash con UTF-8, una regex con emojis (4 bytes) no coincide; por bytes si (prueba en los dos).
        duda=$(export LC_ALL=C; git diff "$primero^" HEAD -- "$archivo" 2>/dev/null \
            | grep -E '^\+' | grep -vE '^\+\+\+' \
            | grep -iE 'deber.{1,2}an?\b|probablemente|posiblemente|seguramente|quiz.{1,2}s?\b|tal vez|supongo|puede que|parece que|al parecer' \
            | grep -vE '🟢 (\*\*)?Verificado|🟡 (\*\*)?Inferido|🟠 (\*\*)?Hip.{1,2}tesis|🔵 (\*\*)?Conocimiento general' \
            | head -3 | cut -c2-160 | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g')
        marca="$(git rev-parse --git-dir 2>/dev/null)/clave-duda-avisada"
        huella_duda=$(printf '%s' "$duda" | git hash-object --stdin 2>/dev/null)
        if [ -n "$duda" ] && [ "$(cat "$marca" 2>/dev/null)" != "$huella_duda" ]; then
            printf '%s' "$huella_duda" > "$marca" 2>/dev/null
            lineas=$(printf '%s' "$duda" | sed 's/^/   - /' | awk '{printf "%s\\n", $0}')
            printf '{"decision":"block","reason":"PROTOCOLO DE HANDOFF - %s tiene lineas agregadas hoy con lenguaje de duda y sin nivel de evidencia (#36):\\n%s\\nAgrega a cada una su nivel completo (🟢 Verificado, 🟡 Inferido, 🟠 Hipotesis o 🔵 Conocimiento general) o reescribila como hecho verificado. Commitea y pushea."}' "$archivo" "$lineas"
            exit 0
        fi
    fi
    if [ "$firmado_hoy" -eq 0 ]; then
        # Aviso que no bloquea: se imprime y la sesión continúa.
        printf 'Recordatorio: %s no esta firmado con la fecha de hoy (%s).\n' \
            "$archivo" "$hoy" >&2
        printf 'El arbol esta limpio, asi que no hay trabajo en riesgo. Firma el\n' >&2
        printf 'handoff antes de cerrar la sesion.\n' >&2
    fi
    exit 0
fi

# --- Construir el motivo del bloqueo ---
#
# El texto se arma con \n literales porque va dentro de un JSON. No se listan
# los nombres de archivo a propósito: escaparlos correctamente es frágil y basta
# con decirle a la persona que corra git status.
motivo="PROTOCOLO DE HANDOFF - hay trabajo sin commitear."

motivo="$motivo\n\nQuedan $sucios archivos sin commitear. Corre:  git status --short"
motivo="$motivo\n   Commitea el trabajo, o ignoralo en .gitignore si es basura."
motivo="$motivo\n   Un archivo sin versionar existe en UNA SOLA computadora."

if [ "$firmado_hoy" -eq 0 ]; then
    motivo="$motivo\n\nDe paso: $archivo tampoco esta firmado con la fecha de hoy ($hoy)."
    motivo="$motivo\n   Actualiza Sprint activo, Plan de referencia, Ultima tarea completada, Siguiente tarea,"
    motivo="$motivo\n   Bloqueadores, Prompt de reanudacion y Modelo sugerido (6 rubros),"
    motivo="$motivo\n   y REEMPLAZA el pie (no lo apiles), segun plantillas/PLANTILLA_HANDOFF.md:"
    motivo="$motivo\n     *Ultima actualizacion: $hoy HH:MM CST - <agente> - <que se hizo>.*"
    motivo="$motivo\n   una linea de Parametros usados y UN solo Flair (cita, dato curioso o pro tip)."
fi

[ -n "$pie" ] && motivo="$motivo\n\n$pie"

motivo="$motivo\n\nSi de verdad necesitas salir asi, crea el archivo"
motivo="$motivo\n.claude/omitir-handoff y borralo despues."

printf '{"decision":"block","reason":"%s"}' "$motivo"
