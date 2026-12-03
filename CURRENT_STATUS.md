# Estado Actual del Proyecto

> Este archivo es el "checkpoint" para reanudación entre sesiones.
> Cada agente IA que cierre una ventana de trabajo debe actualizar este archivo.

## Sprint activo
**Sprint 2** — Publicar la app en el VPS de Clave-Bot con login por correo y volver el repo a privado (D05, TABLERO #99 y #95).

## Plan de referencia
`docs/ROADMAP.md` — Fase 5c. Decisiones: `docs/DECISIONES.md` D05 (publicación) y D03 (intermediario de Drive, en espera).
Backlog: `docs/PENDIENTES.md`. Misiones: `docs/misiones/README.md`.

## Última tarea completada (2026-12-03)
- 🟢 Gerencia decidió montar la app en el VPS de InterServer de Clave-Bot (D05). Se consultaron los documentos del ecosistema
  (`ECOSISTEMA.md` → «VPS de producción», fila #99) y de Clave-Bot (`deploy/vps/Caddyfile`, `docker-compose.yml`,
  `infraestructura-vps.md`): Caddy ya publica `chat.` y `n8n.claveinmuebles.com`; al VPS solo se entra por Tailscale.
- 🟢 Misiones escritas: **M03** (Chrome, Cloudflare: DNS y Access en dos partes) y **M04** (sesión de Clave-Bot: llave de solo
  lectura, clon de `main`, actualización cada 5 min, bloque de Caddy que solo acepta Cloudflare y sirve solo los archivos de la app).
- 🟢 Gerencia informó que la app ya sube a Drive cuando el usuario tiene acceso a la carpeta; la M02 (intermediario) queda en espera.
- 🟢 Se integró `main` (registro de #99 y regla dura 7 de `CLAUDE.md`) en la rama `claude/keen-turing-63ipb3`.
- Antes (2026-12-02): código del intermediario de Drive (D03) probado con simulaciones; GitHub Pages registrado (D04, ya reemplazado).

## Siguiente tarea: Gerencia corre M03 Parte 1 → M04 → M03 Parte 2 → M10 del ecosistema

1. **M03 Parte 1** (Chrome): registro `inspeccion` en nube gris y aplicación de Access con los correos de los inspectores.
2. **M04** (Claude Code en Clave-Bot, en la Minisforum con Tailscale): montaje en el VPS; esperar «M04 terminada».
3. **M03 Parte 2** (Chrome): nube naranja, SSL estricto solo para el subdominio y prueba del login.
4. **M10 del ecosistema:** repo a privado, recién cuando la app abra en el VPS.
5. Sesión de Clave-Inspeccion: verificar con los reportes, mover las misiones a `hechas/` y avisar al desarrollador externo de
   la dirección nueva.

### Decisiones pendientes antes de codificar
1. ¿Se pausa el intermediario de Drive (D03, M02) ahora que la app sube sola? Recomendado: sí, sin borrar el código.
2. Login: se aplica el código por correo (Cloudflare Access), recomendado; Gerencia no eligió entre ese y usuario y contraseña.
3. (c) Dueño del proceso y fronteras con `Clave-Presupuestos` y `Clave-360`; (d) marca frente a `Clave-Branding`.

## Bloqueadores
- [ ] Gerencia: correr M03 y M04 (M04 necesita la computadora con Tailscale; el VPS no se alcanza desde la nube).
- [ ] Gerencia: aprobar la integración de la rama `claude/keen-turing-63ipb3` a `main` (documentos de D03–D05 y el código del intermediario).

## Prompt de reanudación

```text
Lee AI_CONTEXT.md, CHANGELOG.md y CURRENT_STATUS.md antes de hacer nada.

Proyecto: Clave-Inspeccion
Directorio: /home/user/clave-inspeccion

ESTADO: D05 decidida (app en el VPS de Clave-Bot, inspeccion.claveinmuebles.com, login por correo con Cloudflare Access);
misiones M03 (Chrome) y M04 (sesión de Clave-Bot) escritas y sin correr; rama claude/keen-turing-63ipb3 sin integrar a main.

TAREA: con los reportes de M03 y M04, verificar que https://inspeccion.claveinmuebles.com pide el login y abre la app, mover las
misiones a hechas/, actualizar D05 y avisar al ecosistema (M01) para la fila #99.

NO tomes acción hasta que yo confirme.
```

## Modelo sugerido para siguiente tarea

**Opción 1: Claude Code**
- **Entorno:** `Misma ventana o nueva` — el contexto está en los documentos.
- **Familia de Modelo:** `Sonnet` — es completar una constante y probar.
- **Thinking:** `Off` — sin diseño nuevo.
- **Effort:** `Medium` — hay que verificar en Drive que llegó todo.
- **Plan Mode:** `Off` — el plan ya está aprobado (D03).
- **Complejidad:** `Tier 2` — depende de Gerencia.

**Opción 2: Cursor / Antigravity**
- **Entorno:** `Nueva ventana` — abre solo este repo.
- **Familia de Modelo:** `Gemini o Claude equivalente`.
- **Thinking:** `Off`.
- **Effort:** `Medium`.
- **Plan Mode:** `Off`.
- **Complejidad:** `Tier 2`.

---
*Última actualización: 2026-12-03 10:00 CST · Claude Code (nube) — publicación en el VPS de Clave-Bot (D05) y misiones M03 y M04.*
**Parámetros usados:** Familia Opus · Thinking On · Effort Low · Plan Mode Off · Complejidad Tier 2 · Entorno Claude Code (nube, Linux).

> **💡 Claude Code Flair:**
> *   **Pro Tip:** Caddy emite el certificado aunque ninguna ruta del sitio responda: el desafío de Let's Encrypt se atiende antes que los `handle`, por eso conviene emitirlo con la nube gris y encender el proxy después.

<!-- El pie de arriba (firma + parámetros + Flair) se REEMPLAZA en cada cierre. Nunca se agrega debajo del anterior. -->
