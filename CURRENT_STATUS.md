# Estado Actual del Proyecto

> Este archivo es el "checkpoint" para reanudación entre sesiones.
> Cada agente IA que cierre una ventana de trabajo debe actualizar este archivo.

## Sprint activo
**Sprint 2** — Guardar cada inspección en la carpeta de Drive de Clave (D03) con la app publicada en GitHub Pages (D04).

## Plan de referencia
`docs/ROADMAP.md` — Fase 5b (código hecho, falta publicar el intermediario). Decisiones: `docs/DECISIONES.md` D03 y D04.
Backlog: `docs/PENDIENTES.md`.

## Última tarea completada (2026-12-02)
- 🟢 Gerencia eligió guardar en Drive con un intermediario de Apps Script y una clave para cada uno de los 3 inspectores (D03).
- 🟢 Código nuevo: `intermediario-drive/Code.gs` + `appsscript.json` y `envio_drive.js`. Enganches en `app.js` (2 líneas) y una
  sección nueva en el modal de Drive de `index.html`. Probado con Google simulado (clave buena, mala y corta; id inválido;
  reenvío sin duplicar carpeta ni fila; fotos y firmas como archivos) y en Chromium (cola sin clave, clave mala y sin red no
  se guardan, envío y vaciado de la cola). Falta la prueba real con el intermediario publicado.
- 🟢 Repo público con GitHub Pages activo (`gh api`, D04). La carpeta de Drive no está compartida públicamente (permisos leídos).
- 🟢 Hallazgo: recursión infinita al generar el `.xlsx` si la librería del CDN no carga (anotado en `PENDIENTES.md`, sin tocar).

## Siguiente tarea: Gerencia publica el intermediario y se prueba de punta a punta

1. Gerencia corre la misión de Chrome **M02** (`docs/misiones/gerencia/pendientes/M02-2026-12-02-publicar-intermediario-drive.md`):
   crea las 3 claves en Bitwarden, publica el intermediario en script.google.com y trae la dirección `/exec`.
2. El agente pone esa dirección en `URL_INTERMEDIARIO_POR_DEFECTO` (`envio_drive.js`), integra la rama a `main` con la
   aprobación de Gerencia y se prueba con una inspección de prueba.

### Decisiones pendientes antes de codificar
1. (c) Dueño del proceso y frontera con `Clave-Presupuestos` y `Clave-360`.
2. (d) Marca frente a `Clave-Branding`.
3. (g) Link con login (Cloudflare Access) y repo privado otra vez: propuesta sin decidir.

## Bloqueadores
- [ ] Gerencia: correr la misión M02 (publicar el intermediario en su cuenta de Google; Gerencia autoriza los permisos).
- [ ] Gerencia: aprobar la integración de la rama `claude/keen-turing-63ipb3` a `main` (Pages publica desde `main`).

## Prompt de reanudación

```text
Lee AI_CONTEXT.md, CHANGELOG.md y CURRENT_STATUS.md antes de hacer nada.

Proyecto: Clave-Inspeccion
Directorio: /home/user/clave-inspeccion

ESTADO: código del envío a Drive (D03) hecho y probado con simulaciones en la rama claude/keen-turing-63ipb3; falta que
Gerencia publique el intermediario de Apps Script y apruebe integrar la rama a main.

TAREA: con la dirección /exec que pase Gerencia, completar URL_INTERMEDIARIO_POR_DEFECTO en envio_drive.js, integrar a
main con su aprobación y probar de punta a punta con una inspección de prueba.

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
*Última actualización: 2026-12-02 16:50 CST · Claude Code (nube) — envío a Drive por intermediario (D03), GitHub Pages (D04) y misión de Chrome M02.*
**Parámetros usados:** Familia Opus · Thinking On · Effort Low · Plan Mode Off · Complejidad Tier 2 · Entorno Claude Code (nube, Linux).

> **💡 Claude Code Flair:**
> *   **Pro Tip:** Un POST desde el navegador a Apps Script con `Content-Type: text/plain` evita la consulta previa de CORS, que Apps Script no sabe responder.

<!-- El pie de arriba (firma + parámetros + Flair) se REEMPLAZA en cada cierre. Nunca se agrega debajo del anterior. -->
