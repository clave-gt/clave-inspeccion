# Decisiones — Clave-Inspeccion

Una entrada por decisión, numerada `D##`. No se borra ninguna: si cambia, se agrega otra que la reemplaza.

## D01 — El repo adopta la estructura del ecosistema sin tocar el código de la app
- **Fecha:** 2026-12-01 · **Decidió:** Gerencia («se agregaron nuevos repositorios al ecosistema, aplicá la metodología de
  trabajo a los repos nuevos»); ejecutó una sesión headless (TABLERO #95).
- **Contexto:** el repo llegó escrito por un desarrollador externo, sin documentos de norma, handoff ni buzón.
- **Decisión:** se agrega la envoltura de `plantillas/ESTRUCTURA.md`. El código (`app.js`, `index.html`, `styles.css`,
  `assets/`) y el ID de la carpeta de Drive no se modifican.
- **Consecuencias:** lo no decidido (persistencia, publicación, dueño del proceso, marca) queda como pregunta para Gerencia
  en `docs/PRD.md` y `docs/PENDIENTES.md`; no se resuelve por cuenta del agente.

## D02 — El repo pasa a privado
- **Fecha:** 2026-12-01 · **Decidió:** Gerencia (orden registrada en el contrato de la misión #95). 🟢 Al momento de escribir
  esto el repo seguía público; el cambio lo hace Gerencia en GitHub, no esta sesión.
- **Contexto:** el repo es público y la carpeta de Drive está escrita en el código.
- **Decisión:** pasar a privado.
- **Consecuencias:** pregunta (b) del PRD (dónde se publica la app para el campo) queda abierta.
