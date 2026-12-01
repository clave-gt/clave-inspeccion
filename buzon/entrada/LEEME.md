# Buzón de entrada

<!-- ecosistema:buzon-entrada · no se edita aquí: Clave-Ecosistema/plantillas/bloque_buzon_entrada.md, lo propaga scripts/propagar_bloque.py -->
**Qué es:** el buzón de entrada de este repo (`buzon/entrada/`; antes `referencias/`), igual que `00. Buzón/Entrada` del
Drive. Dejá acá lo nuevo (reportes, capturas, documentos), tal como llegó.
Si viene de una misión, nombralo `M##_tema`.

**Pendiente o procesado, de un vistazo:** lo que está **suelto en esta carpeta** está **pendiente**. Lo que está en
`procesados/` ya se procesó y tiene su fila en la tabla **Procesados** de abajo. Si aquí solo están este LEEME y
`procesados/`, no hay nada pendiente.

**Qué hace el agente** (al empezar la sesión; también el turno de noche si la carpeta está en git):
1. Lo lee entero.
2. Pasa lo útil a donde corresponde: `docs/conocimiento/` (con fecha, fuente y nivel de evidencia), `docs/DECISIONES.md`,
   `docs/PENDIENTES.md` o `CHANGELOG.md`.
3. Lo mueve a `procesados/` y agrega su fila en **Procesados**. **Nunca se borra un archivo ni la carpeta.**

**Como el Buzón del Drive (`00. Buzón/Entrada`): lo que entra no se queda.** Cada cosa va a su lugar definitivo y
`procesados/` solo guarda el original con su fila. En el buzón de entrada no viven plantillas, material de trabajo ni nada
que el código lea:
- **Documentos de la empresa o con datos personales** (contratos, DPI, NIT, comprobantes, actas): al Drive, con su
  «LEEME — origen». La fila dice la ruta del Drive. Nunca a git.
- **Lo que el código lee** (machotes, planillas de entrada): a `privado/` del repo (fuera de git), y el código apunta ahí.
  **Lo que el código genera para mandar afuera:** a `buzon/salida/`.
- **Material permanente** (guías, plantillas): a `docs/`. Las plantillas de handoff viejas (`orchestration/`) ya no
  se usan: la norma es `Clave-Ecosistema/plantillas/PLANTILLA_HANDOFF.md`.
- **Capturas con datos de la pantalla** (pestañas, códigos, correos): se procesan, pero no se suben a git.
Si esta carpeta está en `.gitignore`, el turno de noche no la ve: la procesa una sesión en la computadora.
Estructura de todo el repo: `Clave-Ecosistema/plantillas/ESTRUCTURA.md`.
<!-- /ecosistema:buzon-entrada -->

## Procesados

| Fecha | Archivo (en `procesados/`) | Qué era | Qué se hizo / dónde quedó |
|---|---|---|---|
