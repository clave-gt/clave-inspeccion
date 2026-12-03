# M04 — Montar la app de inspección en el VPS de Clave-Bot (D05, D06)

**Fecha:** 2026-12-03 · **Tipo:** Sesión de Claude Code en el repo **Clave-Bot**, en una computadora con Tailscale (la
Minisforum) · **Reporte:** el handoff de Clave-Bot y un resumen que Gerencia pega en la sesión de Clave-Inspeccion.
**Para qué:** que Caddy del VPS sirva la app en `https://inspeccion.claveinmuebles.com`, abierta para quien tenga el link
(D06: sin login), y que el VPS se actualice solo desde `main` del repo, también cuando el repo vuelva a privado.
**Antes:** M03 hecha (registro `inspeccion` → IP del VPS, nube gris). **Después:** M10 del ecosistema (repo a privado).

**Por qué en Clave-Bot y no acá:** el VPS, su `Caddyfile` y su `docker-compose.yml` son de Clave-Bot
(`deploy/vps/`, `docs/conocimiento/infraestructura-vps.md`); una sesión de ese repo carga sus reglas y su hook. Al VPS solo se
entra por Tailscale (D19, D23 de Clave-Bot), que esta sesión de nube no tiene.

**Riesgo:** es el servidor del bot de clientes. El único corte esperado es el reinicio del contenedor de Caddy (segundos),
que afecta también a `chat.` y `n8n.`. Correrla en un horario de poco movimiento.

## Prompt para la sesión de Clave-Bot (copiar desde aquí)

```text
Lee CLAUDE.md, CURRENT_STATUS.md, deploy/vps/README.md y docs/conocimiento/infraestructura-vps.md antes de hacer nada.

MISIÓN (D05 y D06 de Clave-Inspeccion, aprobadas por Gerencia el 2026-12-03: «montemos la app en vps» y «que el que tenga el
link pueda usar la app»): servir la app estática de clave-gt/clave-inspeccion en https://inspeccion.claveinmuebles.com desde
el Caddy del VPS de producción, abierta y sin login, sin tocar Chatwoot, n8n, Postgres ni Redis. Es producción: mostrame el
plan y esperá mi «sí» antes del primer cambio en el VPS.

1. Llave de solo lectura (en el VPS, usuario clave):
   ssh-keygen -t ed25519 -N '' -C vps-bot-inspeccion -f /opt/clave/inspeccion_deploy_key   (permisos 600)
   Desde esta computadora, con gh: agregá la pública como deploy key de SOLO LECTURA en clave-gt/clave-inspeccion
   (gh api repos/clave-gt/clave-inspeccion/keys -f title=vps-bot-lectura -f key="<contenido de .pub>" -F read_only=true).
   La privada no sale del VPS.
2. Clonar main (en el VPS):
   GIT_SSH_COMMAND="ssh -i /opt/clave/inspeccion_deploy_key -o IdentitiesOnly=yes" \
     git clone --depth 1 --branch main git@github.com:clave-gt/clave-inspeccion.git /opt/clave/inspeccion
   git -C /opt/clave/inspeccion config core.sshCommand "ssh -i /opt/clave/inspeccion_deploy_key -o IdentitiesOnly=yes"
3. Actualización automática: crontab del usuario clave, cada 5 minutos:
   */5 * * * * cd /opt/clave/inspeccion && git fetch -q --depth 1 origin main && git reset -q --hard origin/main
   Probala una vez a mano.
4. docker-compose.yml (el del VPS y la plantilla deploy/vps/docker-compose.yml): en el servicio caddy agregá el volumen
   ./inspeccion:/srv/inspeccion:ro
5. Caddyfile (VPS y plantilla): agregá este bloque:

   # Clave-Inspeccion (D05, D06). App estática abierta (sin login); solo se sirven los archivos de la app.
   inspeccion.claveinmuebles.com {
   	encode zstd gzip
   	@permitido path / /index.html /app.js /envio_drive.js /styles.css /assets/*
   	handle @permitido {
   		header Cache-Control "no-cache"
   		root * /srv/inspeccion
   		file_server
   	}
   	handle {
   		respond "Not found" 404
   	}
   }

   Solo esos archivos: nada de .git, docs/, intermediario-drive/ ni .claude/.
6. Antes de aplicar: copia de respaldo de Caddyfile y docker-compose.yml con fecha, y validación con un contenedor aparte:
   docker run --rm -v /opt/clave/Caddyfile:/etc/caddy/Caddyfile:ro caddy:2.11.7 caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
   Si no valida, no se aplica.
7. Aplicar: docker compose up -d caddy (en /opt/clave). Comprobá enseguida que chat. y n8n. responden como antes
   (mismos códigos que en infraestructura-vps.md). Si alguno falla: restaurá los respaldos y docker compose up -d caddy.
8. Comprobar el nuevo sitio: el certificado de Let's Encrypt para inspeccion.claveinmuebles.com se emitió (logs de caddy);
   curl -sI https://inspeccion.claveinmuebles.com responde 200 con TLS válido; /app.js y /styles.css responden 200; y
   /.git/config, /docs/PRD.md y /CLAUDE.md responden 404.
9. Documentar en Clave-Bot (deploy/vps/README.md, infraestructura-vps.md, CHANGELOG.md, CURRENT_STATUS.md) y dejar una
   misión **Para: Clave-Ecosistema** que diga que el VPS de Clave-Bot ahora también sirve Clave-Inspeccion (fila «VPS de
   producción» de ECOSISTEMA.md). Commit y push.
10. Decime «M04 terminada» con: hora del corte de Caddy, códigos de chat. y n8n. antes y después, resultado del paso 8 y el
    commit. Con eso Gerencia abre la app en el teléfono y, si funciona, corre la M10 del ecosistema (repo a privado).
```

## Casos

- **El certificado no se emite** (el registro DNS no resuelve todavía): esperar unos minutos y reintentar; si sigue, revisar en
  Cloudflare que `inspeccion` esté en nube gris y apunte a la IP del VPS.
- **`git clone` falla con «Permission denied (publickey)»:** la deploy key no quedó en el repo o no es la que lee el comando.
  Revisar en GitHub → `clave-inspeccion` → Settings → Deploy keys.
- **Volver atrás por completo:** quitar el bloque del Caddyfile y el volumen, `docker compose up -d caddy`, borrar la línea del
  crontab y la deploy key del repo.

## Criterio de cierre

`chat.` y `n8n.` igual que antes; `https://inspeccion.claveinmuebles.com` abre la app; el VPS tiene `/opt/clave/inspeccion` al
día con `main`; Clave-Bot documentó el cambio y avisó al ecosistema.
