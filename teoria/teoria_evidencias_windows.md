## Teoría y Metodología: Evidencias del Sistema de Archivos en Windows

Documento sobre los artefactos del sistema de archivos NTFS y su relevancia forense.

## 1. Master File Table ($MFT)

La $MFT es la tabla maestra de archivos del sistema NTFS. Cada archivo y directorio del volumen tiene al menos una entrada (record) de 1024 bytes en esta tabla.

**Atributos clave:**
- `$STANDARD_INFORMATION` (SI): Contiene metadatos como fechas de creación, modificación, acceso y cambio del registro (MACE). Este atributo es modificable por aplicaciones mediante llamadas al sistema Windows API, por lo que es susceptible a timestomping.
- `$FILE_NAME` (FN): Contiene el nombre del archivo y sus marcas de tiempo. Se actualiza únicamente cuando el nombre del archivo cambia o se mueve a otro directorio. Es más fiable que SI ya que no es trivial de modificar.
- `$DATA`: Contiene el contenido del archivo. Puede ser residente (almacenado dentro de la MFT) o no residente (en clusters del disco).
- `$LOGGED_UTILITY_STREAM`: Almacena el ZoneId (marcador de zona de descarga) como un ADS (Alternate Data Stream) que indica si un archivo proviene de Internet u otra zona no local.

**Relevancia forense:** La comparación entre los timestamps de `$STANDARD_INFORMATION` y `$FILE_NAME` permite detectar manipulación de fechas (timestomping). El ZoneId ADS indica archivos descargados de Internet, útil para rastrear vectores de infección.

## 2. Prefetch

Los archivos `.pf` se encuentran en `C:\Windows\Prefetch\`. Son creados por Windows para acelerar la carga de aplicaciones, registrando:

- Nombre del ejecutable y su ruta completa.
- Contador de ejecuciones (número de veces que se ha lanzado).
- Última hora de ejecución (8 timestamps diferentes rotativos).
- Lista de archivos cargados durante los primeros segundos de ejecución.

**Relevancia forense:** Permite identificar qué programas se han ejecutado, cuándo y con qué frecuencia. Es una de las fuentes más fiables para reconstruir la actividad del usuario, incluso si el programa fue desinstalado posteriormente.

## 3. Event Logs (.evtx)

Ubicados en `C:\Windows\System32\winevt\Logs\`. Cada `.evtx` es una base de datos estructurada en XML binario.

| Categoría | Archivo | Propósito Forense |
|---|---|---|
| System | `System.evtx` | Eventos del sistema operativo, controladores, arranques/apagados |
| Security | `Security.evtx` | Inicios de sesión, cambios de políticas, uso de privilegios |
| Application | `Application.evtx` | Eventos de aplicaciones instaladas |
| PrintService | `Microsoft-Windows-PrintService/Operational.evtx` | Historial de impresiones |

**Event IDs forenses clave:** 4624 (inicio de sesión exitoso), 4625 (inicio de sesión fallido), 4672 (asignación de privilegios especiales), 4688 (creación de proceso), 4690 (manipulación de ventanas), 1102 (borrado de log de seguridad).

## 4. Jump Lists y Recent Files

**Recent Files:** Ubicados en `%APPDATA%\Microsoft\Windows\Recent`, contienen accesos directos (.lnk) a los archivos abiertos recientemente. Cada .lnk incluye la ruta del archivo original, fechas de apertura, y atributos del volumen.

**Jump Lists:** Ubicadas en `%APPDATA%\Microsoft\Windows\Recent\AutomaticDestinations\`. Son archivos binarios que contienen listas de archivos recientes agrupados por aplicación. Permiten saber qué documentos abrió un usuario con cada programa específico, junto con marcas de tiempo y metadatos de la aplicación.

## 5. Navegadores (Chrome/Edge)

**Google Chrome y Microsoft Edge (basados en Chromium):**

- **Historial:** `%LOCALAPPDATA%\Google\Chrome\User Data\Default\History` (SQLite)
- **Cookies:** `%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cookies` (SQLite)
- **Bookmarks:** `%LOCALAPPDATA%\Google\Chrome\User Data\Default\Bookmarks` (JSON)
- **Descargas:** Incluidas en la base de datos `History`, tabla `downloads`

Cada base de datos SQLite contiene tablas con marcas de tiempo en formato WebKit (microsegundos desde 1601-01-01). La tabla `urls` contiene el historial de navegación, `downloads` los archivos descargados, y `cookies` las cookies almacenadas con sus dominios y fechas de expiración.

**Relevancia forense:** Permite reconstruir la actividad de navegación del usuario, identificar descargas de archivos sospechosos, accesos a sitios web específicos, y credenciales almacenadas en cookies.

## 6. Declaración para Informe Pericial

> "Se analizaron los artefactos del sistema de archivos NTFS, incluyendo la tabla maestra de archivos ($MFT), archivos Prefetch, registros de eventos (.evtx), Jump Lists y bases de datos SQLite de navegación web. La comparación de timestamps entre los atributos $STANDARD_INFORMATION y $FILE_NAME de la MFT permite detectar posibles manipulaciones temporales. Los artefactos recolectados proporcionan una línea temporal fiable de la actividad del usuario y del sistema, constituyendo evidencia digital admisible en sede pericial."
