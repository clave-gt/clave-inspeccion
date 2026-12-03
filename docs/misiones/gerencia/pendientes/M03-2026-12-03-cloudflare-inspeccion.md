# M03 — Dirección `inspeccion.claveinmuebles.com` en Cloudflare (D05, D06)

**Fecha:** 2026-12-03 (simplificada el mismo día por D06: sin login) · **Tipo:** Escritura acotada (extensión Claude in
Chrome) · **Cuenta:** Cloudflare de **info@clave.gt** (E59) · **Reporte:** en el chat de la extensión; Gerencia lo pega en la
sesión de Claude Code de Clave-Inspeccion.
**Para qué:** que `inspeccion.claveinmuebles.com` apunte al VPS de Clave-Bot, donde la M04 monta la app. Se corre **antes**
de la M04: el VPS necesita que el nombre ya apunte a su IP para sacar el certificado.

**Lo verificado antes de escribirla:**
- 🟢 La zona `claveinmuebles.com` está en Cloudflare, plan Free; `chat` y `n8n` apuntan con registro A a **162.35.122.188**
  en «DNS only» (`Clave-Bot/docs/conocimiento/infraestructura-vps.md`, M13 del 2026-10-14).
- 🟠 **Hipótesis:** que la zona esté en la cuenta de info@clave.gt. El PASO 1 lo comprueba.
- 🔵 **Conocimiento general:** los nombres de menús y botones no se vieron hoy en pantalla; el prompt manda detenerse si algo
  no coincide.

> Si la extensión ofrece optimizar el prompt: **usarlo tal como está** (A5).

## Prompt (copiar desde aquí)

```text
MISIÓN M03 — CREAR UN REGISTRO DNS EN CLOUDFLARE. Hacé solo lo que dice esta lista, en este orden. Si una pantalla no coincide
con lo descrito, DETENETE y decí qué viste, sin improvisar.

CUENTA (antes de cualquier cambio): en https://dash.cloudflare.com abrí el menú de la cuenta (arriba a la derecha) y leé el
correo. Tiene que ser info@clave.gt. Si no coincide, DETENETE.

PROHIBIDO (sin excepciones): tocar los registros DNS existentes (en especial «chat» y «n8n»); cambiar el modo SSL/TLS u otra
configuración de la zona; datos de pago o cambios de plan; crear o ver tokens de API; borrar cualquier cosa.

PASO 1 (comprobar). En la lista de sitios, abrí «claveinmuebles.com». Si no aparece en esta cuenta, DETENETE y reportá qué
sitios ves.

PASO 2 (registro DNS). «DNS → Records» → «Add record»: Type = A ; Name = inspeccion ; IPv4 address = 162.35.122.188 ;
Proxy status = APAGADO (nube gris, «DNS only») ; TTL = Auto. Guardá. Si ya existe un registro «inspeccion», no lo cambies:
DETENETE y reportá qué tiene.

PASO 3 (comprobar). En la lista de registros, confirmá que «inspeccion» quedó tipo A, 162.35.122.188, nube gris, y que
«chat» y «n8n» siguen igual que antes.

REPORTE FINAL: cuenta vista; si «claveinmuebles.com» está en esta cuenta; el registro «inspeccion» creado (tipo, IP, nube
gris); que «chat» y «n8n» no cambiaron; y cualquier pantalla que no coincidiera.
```

## Qué vas a ver en el formulario (copia para Gerencia)

| Type | Name | IPv4 address | Proxy status | TTL |
|---|---|---|---|---|
| A | `inspeccion` | `162.35.122.188` (la IP del VPS de Clave-Bot) | DNS only (nube gris) | Auto |

## Casos

- **`claveinmuebles.com` no está en la cuenta de info@clave.gt:** no se crea nada. Traé el dato: hay que ver en qué cuenta está.
- **Ya existe un registro `inspeccion`:** no se pisa. Traé lo que tiene.
- **Querés otro nombre** (ej. `app.` o un dominio de Clave Construcción): avisalo antes de correrla; cambian esta misión y la M04.

## Después de correrla

1. Correr la **M04** (sesión de Clave-Bot que monta la app en el VPS).
2. Con la app abriendo en la dirección nueva, Gerencia corre la **M10 del ecosistema** (repo a privado). El VPS sigue
   actualizándose con su llave de solo lectura.
3. Mover esta misión a `gerencia/hechas/` y actualizar `docs/misiones/README.md`.

## Criterio de cierre

`inspeccion` → 162.35.122.188 en nube gris; `chat` y `n8n` sin cambios.
