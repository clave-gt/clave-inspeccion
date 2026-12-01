---
description: Segunda opinión de Codex (solo lectura) sobre las preguntas técnicas que esta sesión le hizo a Gerencia
argument-hint: '[pregunta o tema; vacío = las preguntas que dejaste pendientes]'
allowed-tools: Bash(node:*), Bash(ls:*), Bash(git:*), Read, Grep, Glob, Write
---

<!-- Copia canónica: Clave-Ecosistema/plantillas/comandos/consultar-codex.md (lección E47).
     Lo copia scripts/propagar_hook.ps1 a .claude/commands/ de todos los repos. -->

# Consultar a Codex

Gerencia usa este comando en lugar de copiar tus preguntas a ChatGPT. Codex corre en **solo
lectura** sobre este mismo repo: ve el código, no esta conversación.

## 1. Qué se consulta

- Si hay argumentos, consultá eso: `$ARGUMENTS`.
- Si no, tomá las preguntas que le dejaste pendientes a Gerencia en esta sesión.

Separalas en dos grupos y decílo antes de consultar:

| Grupo | Ejemplos | Qué hacés |
|---|---|---|
| **Técnicas** | cómo implementar, qué opción de diseño, por qué falla, qué dato está bien | Van a Codex |
| **De Gerencia** | prioridades, aprobar, preferencias del negocio, plata, personas, cosas que solo Gerencia sabe | **No van.** Siguen siendo de Gerencia; Codex no sabe más que vos del negocio |

Si no queda ninguna técnica, decílo y no corras nada.

## 2. El prompt (Codex no ve esta conversación)

Escribilo con Write en un archivo temporal (`$TEMP/consulta_codex.md` o tu scratchpad), en español:

1. Repo y qué se está haciendo, en 3–5 líneas.
2. Cada pregunta, con las opciones que consideraste y lo que ya sabés.
3. Las reglas del `CLAUDE.md` de este repo que restringen la respuesta.
4. **Si la pregunta ya tiene respuesta** (de Gerencia, de otra IA o tuya), la consulta va **a ciegas**: las mismas
   preguntas y opciones, **sin** las respuestas, y nombrando el archivo o la sección que Codex **no** debe leer (M18 de
   Clave-Bot, E49).
5. Pedido: "Diagnóstico de solo lectura, no edites nada. Respondé en español. Para cada pregunta:
   recomendación, por qué, y si lo verificaste (lo ejecutaste o leíste, con archivo:línea) o es inferido."

**Nunca** pongas en el prompt claves, tokens, cuentas bancarias ni datos personales (nombres, DPI, salarios).

## 3. Correrlo

```bash
node "$(ls -d ~/.claude/plugins/cache/openai-codex/codex/*/ | sort -V | tail -1)scripts/codex-companion.mjs" task --prompt-file "<archivo>"
```

**Nunca** agregues `--write`. Sin él, Codex corre en un sandbox de solo lectura. Si Codex no está disponible
(rutina de la nube, sin plugin, sin sesión o con error), seguí sin él y decílo en el resumen; en esta PC, si falta la
sesión, decile también a Gerencia que corra `/codex:setup`. Codex no escribe; este comando solo escribe el prompt temporal.

Cuándo es obligatorio (regla de Gerencia 2026-10-22, `.claude/gerencia.md`): antes de dejarle a Gerencia una
pregunta técnica, antes de propagar una norma o despachar una misión de escritura, y al revisar el código de la noche.

## 4. Lo que le mostrás a Gerencia

Lo que dice Codex es 🟡 **Inferido** hasta que lo verifiques vos con un comando (regla de evidencia).

| Pregunta | Codex recomienda | Yo verifiqué | ¿Coincidimos? |
|---|---|---|---|

Si la consulta fue a ciegas, la tabla es `Decidido | Codex | ¿Coinciden?` y **solo se reabren las que difieren**, una por
una, con su explicación. Los errores que Codex encuentre y verifiques en el código se corrigen sin esperar decisión: son
errores, no preferencias. Si las respuestas de Gerencia vinieron de otra IA, se registran igual: la decisión sigue siendo suya.

Después, en una línea por pregunta: qué harías vos ahora y por qué. Si hay desacuerdo, mostralo, no lo
resuelvas en silencio. Las preguntas de Gerencia van aparte, sin respuesta de Codex.

Límites conocidos: en solo lectura Codex **no puede correr pruebas que crean archivos temporales**
(dio 37/42 cuando eran 42/42); las pruebas las corrés vos. Lee también archivos que git ignora: no lo
uses en un repo cuyo `referencias/` tenga datos personales sin avisarle a Gerencia.
