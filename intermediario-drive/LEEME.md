# Intermediario de Drive (Apps Script)

Recibe cada inspección que envía la app y la guarda en la carpeta de Drive de Clave: una subcarpeta por inspección
(`inspeccion.json`, fotos y firmas) y una sola hoja maestra con una fila por inspección. Decisión: `docs/DECISIONES.md` D03.

**Este código no corre desde el repo**: se copia a script.google.com y se publica como aplicación web desde la cuenta de
Google de Clave. Las instrucciones completas para Gerencia se dieron en el chat del 2026-12-02; esto es una copia.

## Publicarlo (lo hace Gerencia)

1. En Bitwarden, crear una clave por inspector con el generador (24 caracteres o más). Nunca se escriben en el repo ni en el chat.
2. Entrar a <https://script.google.com> con la cuenta que administra la carpeta de Drive y crear un **Proyecto nuevo**.
   Nombre: `Clave-Inspeccion — intermediario Drive`.
3. Borrar el contenido de `Código.gs` y pegar el de `Code.gs` de esta carpeta. Guardar.
4. **Configuración del proyecto** (engranaje) → **Propiedades del script** → **Agregar propiedad del script**:
   - `CARPETA_ID`: el ID de la carpeta, el mismo de `DEFAULT_DRIVE_FOLDER_ID` en `app.js`.
   - `CLAVE_<NOMBRE>` por inspector (p. ej. `CLAVE_JUAN`): la clave, pegada desde Bitwarden.
5. **Implementar** → **Nueva implementación** → tipo **Aplicación web** · Ejecutar como: **Yo** · Quién tiene acceso:
   **Cualquier usuario** → **Implementar** → autorizar con la misma cuenta → copiar la **URL de la aplicación web** (`/exec`).
6. Abrir esa URL en el navegador: tiene que responder `{"ok":true,"servicio":"clave-inspeccion-intermediario","version":1}`.
7. La URL (no es secreta) va en `URL_INTERMEDIARIO_POR_DEFECTO` de `envio_drive.js`.

## Mantenimiento

- **Bloquear a un inspector:** borrar su propiedad `CLAVE_<NOMBRE>`. Vale de inmediato.
- **Cambiar el código sin cambiar la URL:** **Implementar** → **Gestionar implementaciones** → lápiz → Versión: **Nueva
  versión** → **Implementar**.
- `HOJA_ID` la crea el script la primera vez; si se borra, crea una hoja maestra nueva.
- `appsscript.json` es opcional: Apps Script detecta solo los permisos (Drive y Hojas de cálculo). Sirve de referencia.
