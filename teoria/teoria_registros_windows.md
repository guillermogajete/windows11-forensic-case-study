## Teoría y Metodología: Registro de Windows

Documento sobre la estructura del registro de Windows y su valor forense.

* **Ruta:** `C:\Windows\System32\config\`

## 1. Hives Principales

| Hive | Ruta física | Contenido | Relevancia Forense |
|---|---|---|---|
| SYSTEM | `C:\Windows\System32\config\SYSTEM` | Configuración de arranque, controladores | Crítica |
| SOFTWARE | `C:\Windows\System32\config\SOFTWARE` | Configuración de software instalado | Crítica |
| SAM | `C:\Windows\System32\config\SAM` | Cuentas de usuario y hashes de contraseñas | Crítica |
| SECURITY | `C:\Windows\System32\config\SECURITY` | Políticas de seguridad y auditoría | Importante |
| DEFAULT | `C:\Windows\System32\config\DEFAULT` | Perfil de usuario por defecto | Útil |

## 2. Vistas Lógicas del Registro

- **HKLM (HKEY_LOCAL_MACHINE):** Contiene la configuración general del sistema, incluye las subclaves `SYSTEM`, `SOFTWARE`, `SAM` y `SECURITY`. Es la vista más relevante en análisis forense.
- **HKCU (HKEY_CURRENT_USER):** Almacena la configuración del usuario que ha iniciado sesión. Se carga desde `NTUSER.DAT` en el perfil del usuario.
- **HKU (HKEY_USERS):** Contiene la configuración de todos los usuarios con perfil cargado en el sistema.
- **HKCR (HKEY_CLASSES_ROOT):** Asociaciones de extensiones de archivo y clases COM. Es un enlace a `SOFTWARE\Classes`.
- **HKCC (HKEY_CURRENT_CONFIG):** Perfil de hardware actual, información sobre la configuración del equipo en el arranque.

## 3. Claves Forenses Relevantes

| Clave | Propósito Forense |
|---|---|
| `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*` | Programas instalados |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\WordWheelQuery` | Historial de búsquedas |
| `HKLM\SYSTEM\CurrentControlSet\Services` | Servicios del sistema |
| `HKLM\SYSTEM\CurrentControlSet\Control\DeviceClasses\*` | Dispositivos USB conectados |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU` | Comandos ejecutados desde Ejecutar |
| `HKLM\SYSTEM\CurrentControlSet\Enum\USBSTOR\*` | Historial de dispositivos USB almacenados |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist\{GUID}\Count` | Recuento de ejecuciones de aplicaciones |

## 4. Declaración para Informe Pericial

> "Se examinaron las colmenas del registro de Windows (SYSTEM, SOFTWARE, SAM, SECURITY) mediante herramientas forenses especializadas. Se identificaron los programas instalados, servicios configurados, dispositivos USB conectados, y trazas de actividad del usuario. El análisis del registro permite reconstruir la línea temporal de eventos y la actividad del usuario en el sistema, constituyendo una fuente de evidencia fundamental en la investigación."
