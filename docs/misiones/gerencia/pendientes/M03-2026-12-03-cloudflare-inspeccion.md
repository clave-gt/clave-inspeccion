# M03 — Dirección `inspeccion.claveinmuebles.com` y login por correo (Cloudflare) (D05)

**Fecha:** 2026-12-03 · **Tipo:** Escritura acotada (extensión Claude in Chrome) · **Cuenta:** Cloudflare de **info@clave.gt**
(E59) · **Reporte:** en el chat de la extensión; Gerencia lo pega en la sesión de Claude Code de Clave-Inspeccion.
**Para qué:** que los inspectores abran la app en `https://inspeccion.claveinmuebles.com` y que solo entren sus correos.
**Se corre en DOS partes:** la Parte 1 antes de la misión M04 (montaje en el VPS) y la Parte 2 cuando la M04 termine.

**Lo verificado antes de escribirla:**
- 🟢 La zona `claveinmuebles.com` está en Cloudflare, plan Free; `chat` y `n8n` apuntan con registro A a **162.35.122.188**
  en «DNS only» (`Clave-Bot/docs/conocimiento/infraestructura-vps.md`, M13 del 2026-10-14).
- 🟢 Zero Trust ya está activo en la cuenta de info@clave.gt y protege Clave-Panel con Access (M06 del ecosistema, 2026-11-12).
- 🟠 **Hipótesis:** que la zona `claveinmuebles.com` esté en la misma cuenta que Zero Trust. La Parte 1 lo comprueba.
- 🔵 **Conocimiento general:** los nombres de menús y botones de abajo no se vieron hoy en pantalla. Por eso el prompt manda
  detenerse si algo no coincide.

**Antes de lanzarla (Gerencia):** en el prompt de la Parte 1, reemplazá `<CORREO1>`, `<CORREO2>` y `<CORREO3>` por el correo de
cada inspector (el que usan en el teléfono). Los correos no se guardan en el repo. Abrí Chrome en el perfil de info@clave.gt.

> Si la extensión ofrece optimizar el prompt: **usarlo tal como está** (A5).

## Parte 1 — antes de la M04 (copiar desde aquí)

```text
MISIÓN M03, PARTE 1 — CREAR UN REGISTRO DNS Y UNA APLICACIÓN DE CLOUDFLARE ACCESS. Hacé solo lo que dice esta lista, en este
orden. Si una pantalla no coincide con lo descrito, DETENETE y decí qué viste, sin improvisar. Si este prompt todavía dice
«<CORREO», DETENETE y pedí los correos.

CUENTA (antes de cualquier cambio): en https://dash.cloudflare.com abrí el menú de la cuenta (arriba a la derecha) y leé el
correo. Tiene que ser info@clave.gt. Si no coincide, DETENETE.

PROHIBIDO (sin excepciones): tocar los registros DNS existentes (en especial «chat» y «n8n», que deben seguir en «DNS only»);
cambiar el modo SSL/TLS de toda la zona; datos de pago o cambios de plan; crear o ver tokens de API; borrar cualquier cosa.

PASO 1 (comprobar). En la lista de sitios, abrí «claveinmuebles.com». Si no aparece en esta cuenta, DETENETE y reportá qué
sitios ves. Anotá: el modo de «SSL/TLS → Overview» (Off, Flexible, Full o Full (strict)), sin cambiarlo.

PASO 2 (registro DNS). «DNS → Records» → «Add record»: Type = A ; Name = inspeccion ; IPv4 address = 162.35.122.188 ;
Proxy status = APAGADO (nube gris, «DNS only») ; TTL = Auto. Guardá. Si ya existe un registro «inspeccion», no lo cambies:
DETENETE y reportá qué tiene.

PASO 3 (aplicación de Access). Abrí https://one.dash.cloudflare.com (Zero Trust) → «Access» → «Applications» → «Add an
application» → «Self-hosted». Completá:
  - Application name = Clave-Inspeccion
  - Session Duration = 1 month (si no existe, la más larga que ofrezca, y anotala)
  - Application domain: Subdomain = inspeccion ; Domain = claveinmuebles.com ; Path = vacío
  - Identity providers / login methods = One-time PIN (dejá solo esa si te deja elegir)
Política (Add a policy): Policy name = Inspectores ; Action = Allow ; Include → Selector «Emails» → valores:
  <CORREO1> , <CORREO2> , <CORREO3> , info@clave.gt
No agregues reglas «Require» ni «Exclude». Guardá la aplicación.

REPORTE FINAL: cuenta vista; si «claveinmuebles.com» está en esta cuenta; el modo SSL/TLS que tenía la zona (sin cambiarlo);
el registro «inspeccion» creado (tipo, IP, nube gris); la aplicación «Clave-Inspeccion» creada (dominio, duración de sesión,
método de login, cuántos correos en la política, sin escribirlos); y cualquier pantalla que no coincidiera.
```

## Parte 2 — después de que la M04 avise que terminó (copiar desde aquí)

```text
MISIÓN M03, PARTE 2 — ENCENDER EL PROXY DE CLOUDFLARE PARA UN SOLO SUBDOMINIO. Hacé solo lo que dice esta lista. Si una
pantalla no coincide, DETENETE y decí qué viste.

CUENTA: en https://dash.cloudflare.com, el correo de la sesión tiene que ser info@clave.gt. Si no, DETENETE.

PROHIBIDO: tocar cualquier registro DNS que no sea «inspeccion»; cambiar el modo SSL/TLS de TODA la zona; datos de pago;
tokens de API; borrar cualquier cosa.

PASO 1 (SSL solo para este subdominio). En «claveinmuebles.com» → «Rules» → «Configuration Rules» (o «Rules → Overview →
Create rule → Configuration Rule») → «Create rule»: Rule name = Inspeccion SSL estricto ; Field = Hostname ; Operator =
equals ; Value = inspeccion.claveinmuebles.com ; en la configuración elegí «SSL» = «Full (strict)». Deploy. Si la opción
«SSL» no existe en Configuration Rules, DETENETE y reportá qué opciones ofrece.

PASO 2 (proxy). «DNS → Records» → editá SOLO el registro «inspeccion» → Proxy status = ENCENDIDO (nube naranja) → Save.

PASO 3 (comprobar). Abrí una ventana de incógnito y entrá a https://inspeccion.claveinmuebles.com . Tiene que aparecer la
pantalla de Cloudflare Access pidiendo un correo. Escribí info@clave.gt y pedí el código. DETENETE y decime: «Te llegó un
código a info@clave.gt; pegalo vos». Cuando yo lo pegue, la app de inspección tiene que abrir. Anotá lo que se ve.

REPORTE FINAL: la regla creada (nombre, hostname, SSL); el registro «inspeccion» en nube naranja; si apareció el login de
Access; si después del código abrió la app; y cualquier pantalla que no coincidiera.
```

## Qué vas a ver en cada formulario (copia para Gerencia)

**A. Registro DNS** (Parte 1, PASO 2)

| Type | Name | IPv4 address | Proxy status | TTL |
|---|---|---|---|---|
| A | `inspeccion` | `162.35.122.188` (la IP del VPS de Clave-Bot) | DNS only (nube gris) en la Parte 1; Proxied (naranja) en la Parte 2 | Auto |

**B. Aplicación de Access** (Parte 1, PASO 3)

| Application name | Session Duration | Subdomain | Domain | Path | Login method | Policy name | Action | Include → Emails |
|---|---|---|---|---|---|---|---|---|
| `Clave-Inspeccion` | 1 month | `inspeccion` | `claveinmuebles.com` | dejar vacío | One-time PIN | `Inspectores` | Allow | Los 3 correos de los inspectores + `info@clave.gt` |

**C. Regla de configuración** (Parte 2, PASO 1)

| Rule name | Field | Operator | Value | SSL |
|---|---|---|---|---|
| `Inspeccion SSL estricto` | Hostname | equals | `inspeccion.claveinmuebles.com` | Full (strict) |

## Casos

- **`claveinmuebles.com` no está en la cuenta de info@clave.gt:** no se crea nada. Traé el dato: hay que ver en qué cuenta está.
- **Ya existe un registro `inspeccion`:** no se pisa. Traé lo que tiene.
- **«SSL» no aparece en Configuration Rules:** no se cambia el SSL de toda la zona, porque puede afectar al sitio web. Traé el dato.
- **Después de la Parte 2 la página da error 52x o «Too many redirects»:** volvé el registro `inspeccion` a nube gris (eso
  apaga el login pero no rompe nada más) y traé el error a la sesión.
- **Agregar o sacar un inspector después:** Zero Trust → Access → Applications → `Clave-Inspeccion` → Policies → `Inspectores`
  → editar la lista de correos. Vale de inmediato.

## Después de correrla

1. Parte 1 hecha: correr la **M04** (sesión de Clave-Bot que monta la app en el VPS).
2. M04 hecha: correr la **Parte 2**.
3. Con la app abriendo detrás del login, Gerencia corre la **M10 del ecosistema** (repo a privado). El VPS sigue
   actualizándose con su llave de solo lectura.
4. Mover esta misión a `gerencia/hechas/` y actualizar `docs/misiones/README.md`.

## Criterio de cierre

`https://inspeccion.claveinmuebles.com` pide el correo, deja entrar solo a los de la lista y abre la app. `chat.` y `n8n.` sin cambios.
