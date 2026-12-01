# Estado Actual del Proyecto

> Este archivo es el "checkpoint" para reanudación entre sesiones.
> Cada agente IA que cierre una ventana de trabajo debe actualizar este archivo.

## Sprint activo
**Sprint 1** — Incorporar Clave-Inspeccion a la norma del ecosistema (TABLERO #95) y dejar a Gerencia las decisiones de fondo.

## Plan de referencia
`docs/ROADMAP.md` — Fases 1 y 2 hechas por el desarrollador externo; Fase 3 (norma del ecosistema) hecha; Fases 4 y 5 esperan a
Gerencia. Backlog y preguntas: `docs/PENDIENTES.md`.

## Última tarea completada (2026-12-01)
- 🟢 Se incorporó el repo a la norma (#95): `CLAUDE.md` (con el bloque de handoff literal), `AI_CONTEXT.md`, `CHANGELOG.md`, `docs/`
  (PRD, ROADMAP, DECISIONES, PENDIENTES, conocimiento, misiones), `buzon/` y `.gitignore`. `README.md` gana una sección «Estructura».
- 🟢 No se tocó código de la app (`app.js`, `index.html`, `styles.css`, `assets/`), ni `.claude/`, ni `.githooks/`; el ID de la
  carpeta de Drive no se copió a ningún documento.
- 🟢 `.gitignore` ignora los `.json` exportados porque `app.js` tiene nombres reconocibles (`*_CLAVE.json`, `Base_de_Datos_CLAVE_*.json`).
- 🟢 Hallazgo para Gerencia: `app.js` solo lee el token de Drive de `localStorage`; no hay campo en la interfaz que lo escriba.

## Siguiente tarea: Gerencia cierra #95 y responde las preguntas abiertas

Pasar el repo a privado, revisar con quién está compartida la carpeta de Drive configurada en `app.js` y decidir lo que el
agente no decide por su cuenta.

### Decisiones pendientes antes de codificar
1. (a) Persistencia: ¿`localStorage` + `.xlsx` en Drive se mantiene como provisional, o se pasa a base gestionada (Gate 2 del ecosistema)?
2. (b) Publicación: ¿dónde la abre el inspector en campo ahora que el repo es privado, y quién la publica?
3. (c) Dueño del proceso y frontera con `Clave-Presupuestos` y `Clave-360` (el paquete Premium promete un tour 360° que la app solo enlaza).
4. (d) Marca: «CLAVE CONSTRUCCIÓN» y logo propio frente a `Clave-Branding`.
5. (f) Token de Drive: ¿quién lo emite y cómo se carga en el navegador?

## Bloqueadores
- [ ] Gerencia: pasar el repo a privado y revisar el uso compartido de la carpeta de Drive (#95).
- [ ] Gerencia: respuestas a (a)-(d) y (f); sin ellas no se planifica código nuevo.

## Prompt de reanudación

```text
Lee AI_CONTEXT.md, CHANGELOG.md y CURRENT_STATUS.md antes de hacer nada.

Proyecto: Clave-Inspeccion
Directorio: /home/user/clave-inspeccion

ESTADO: repo incorporado a la norma del ecosistema (#95); código de la app sin tocar; esperando respuestas de Gerencia a las preguntas de docs/PRD.md.

TAREA: según lo que Gerencia haya decidido en (a)-(d) y (f), registrarlo en docs/DECISIONES.md y planificar la fase siguiente en docs/ROADMAP.md.

NO tomes acción hasta que yo confirme.
```

## Modelo sugerido para siguiente tarea

**Opción 1: Claude Code**
- **Entorno:** `Nueva ventana` — la tarea es de documentación y decisiones, sin contexto previo que arrastrar.
- **Familia de Modelo:** `Sonnet` — alcanza para documentos y registro de decisiones.
- **Thinking:** `Off` — no hay diseño complejo.
- **Effort:** `Medium` — hay que contrastar con el PRD y el ecosistema.
- **Plan Mode:** `On` — se decide el rumbo antes de escribir.
- **Complejidad:** `Tier 2` — depende de decisiones de Gerencia.

**Opción 2: Cursor / Antigravity**
- **Entorno:** `Nueva ventana` — abre solo este repo.
- **Familia de Modelo:** `Gemini o Claude equivalente` — para editar documentos.
- **Thinking:** `Off` — sin razonamiento largo.
- **Effort:** `Medium` — revisar contra `docs/PRD.md`.
- **Plan Mode:** `On` — no actuar sin confirmación.
- **Complejidad:** `Tier 2` — igual que arriba.

---
*Última actualización: 2026-12-01 10:34 CST · Claude Code (worker) — incorporó el repo a la norma del ecosistema (#95).*
**Parámetros usados:** Familia Sonnet · Thinking Off · Effort Medium · Plan Mode Off · Complejidad Tier 2 · Entorno Claude Code (nube, Linux).

> **💡 Claude Code Flair:**
> *   **Pro Tip:** Un `.gitignore` agregado después de que un archivo ya se versionó no lo quita del historial; por eso conviene crearlo antes del primer commit de datos.

<!-- El pie de arriba (firma + parámetros + Flair) se REEMPLAZA en cada cierre. Nunca se agrega debajo del anterior. -->
