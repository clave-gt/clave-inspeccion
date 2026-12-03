# Misiones

<!-- Forma común: Clave-Ecosistema/plantillas/misiones_README.md (ESTRUCTURA.md → «Misiones: dos dueños, dos carpetas»). -->

Dos dueños, dos carpetas (igual que `Clave-Ecosistema/misiones/`, lección E30). **Solo la de 🧑 es de Gerencia.**

| | Carpeta | Qué hay | Quién la corre |
|---|---|---|---|
| 🧑 **Gerencia** | `gerencia/pendientes/` | Misiones para la extensión Claude in Chrome o pasos a mano (prompts listos) | Gerencia (o el agente, si la sesión tiene Chrome y Gerencia lo pide) |
| 🧑 | `gerencia/hechas/` | Las ya corridas; sus reportes quedan en `buzon/entrada/procesados/` | — |
| 🤖 **Ecosistema** | `ecosistema/` | Lecciones, reglas y pedidos `**Para:** Clave-Ecosistema`. **No las corre Gerencia**: las recoge el ecosistema | Clave-Ecosistema |

Regla: una misión de 🧑 está en `pendientes/` **o** en `hechas/`, nunca en las dos. Se numeran `M##-fecha-tema.md`
(una sola numeración para las tres carpetas).

## Cómo correr una misión de 🧑

1. Abrí el archivo y copiá **solo** el bloque `text` del prompt.
2. Pegalo en la extensión. Si pregunta si quiere **optimizar el prompt**, elegí **usarlo como está** (A5): las
   restricciones "solo lectura", "esperá mi sí" o "no copies claves" no se pueden suavizar.
3. Guardá el reporte en `buzon/entrada/` con el nombre que indica la misión (`M##_tema.md`).
4. En la próxima sesión, el agente lo destila en `docs/conocimiento/` y mueve la misión a `gerencia/hechas/`.

## 🧑 Gerencia: pendientes (`gerencia/pendientes/`)

| # | Tema | Estado |
|---|---|---|
| M02 | Crear las claves de los 3 inspectores en Bitwarden y publicar el intermediario de Drive (D03) | en espera: la app ya sube a Drive sola (2026-12-03); falta que Gerencia diga si se pausa |
| M03 | Cloudflare: dirección `inspeccion.claveinmuebles.com` y login por correo (D05). Dos partes | pendiente (2026-12-03) |
| M04 | Sesión de Clave-Bot: montar la app en el VPS (Caddy, llave de solo lectura, actualización cada 5 min) (D05) | pendiente (2026-12-03), entre la Parte 1 y la Parte 2 de la M03 |

## 🤖 Ecosistema (`ecosistema/`) — no son de Gerencia

| # | Tema | Estado |
|---|---|---|
| M01 | Publicación en el VPS de Clave-Bot (D05, reemplaza Pages) y Drive: actualizar `ECOSISTEMA.md` y la fila #99 | abierta (2026-12-02, ampliada 2026-12-03) |

## 🧑 Gerencia: hechas (`gerencia/hechas/`)

| # | Tema | Estado |
|---|---|---|
| — | Ninguna | |

Los reportes marcan cada dato como 🟢 Verificado, 🟡 Inferido, 🟠 Hipótesis o 🔵 Conocimiento general.
