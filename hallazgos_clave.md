# Hallazgos Clave — Kit de Recolección Forense en Vivo — Windows 11

> Resumen ejecutivo de los hallazgos obtenidos durante la adquisición forense en vivo sobre Windows 11 Enterprise (build 26100). Se recolectaron y documentaron más de 25 artefactos digitales aplicando la Order of Volatility (RFC 3227) y utilizando un script batch automatizado como herramienta principal de captura.

---

## 1. Identidad del equipo

| Aspecto | Detalle |
|---|---|
| **Caso** | Caso_Windows11 |
| **Examinador** | Guillermo Cañavate Gajete |
| **Dispositivo** | Máquina Virtual Windows 11 (VirtualBox) |
| **Sistema operativo** | Windows 11 Enterprise — build 26100 |
| **Fecha de adquisición** | 13/05/2026 |
| **Herramienta principal** | `recoleccion2.2.bat` |
| **Enfoque** | Live Response desde USB protegido (solo lectura) |
| **Principio rector** | Order of Volatility (RFC 3227) |

---

## 2. Evidencias recolectadas

| Artefacto | Herramienta | Estado |
|---|---|---|
| Memoria RAM | DumpIt (Comae Toolkit) | ✅ Capturado (SHA256) |
| Procesos activos | `tasklist.exe /V` | ✅ Capturado |
| Estadísticas del kernel | `psinfo.exe` (Sysinternals) | ✅ Capturado |
| Hives del Registro | `reg.exe save` — SYSTEM, SOFTWARE, SAM, SECURITY, DEFAULT | ✅ Capturados |
| MFT completa | `MFTECmd.exe` (Zimmerman Tools) | ✅ Exportada a CSV |
| Prefetch | `robocopy` — archivos `.pf` | ✅ Copiados |
| Logs de eventos | `robocopy` — archivos `.evtx` | ✅ Copiados |
| Programas instalados | Registry (PowerShell) | ✅ Exportado |
| Persistencia (Autoruns) | `autorunsc64.exe` (Sysinternals) | ✅ Exportado |
| Historial navegadores | Chrome/Edge — bases de datos SQLite | ✅ Copiado |
| Historial de comandos | `ConsoleHost_history.txt` | ✅ Capturado |
| Archivo HOSTS | `C:\Windows\System32\drivers\etc\hosts` | ✅ Copiado |
| Configuración de red | `ipconfig`, `route`, `arp` | ✅ Capturado |
| Conexiones activas | `netstat -ano` | ✅ Capturado |
| Tareas programadas | `schtasks /query` | ✅ Capturado |
| Servicios | `sc query` | ✅ Capturado |
| Parches instalados | `Get-HotFix` (PowerShell) | ✅ Capturado |
| Programas ejecutados | `ExecutedProgramsList.exe` (NirSoft) | ✅ Capturado |
| Actividad reciente | `LastActivityView.exe` (NirSoft) | ✅ Capturado |
| Estado BitLocker | `manage-bde.exe` | ✅ Capturado |
| Carpetas compartidas | `net share` | ✅ Capturado |
| Variables de entorno | `set` (cmd) | ✅ Capturado |
| Portapapeles | `Get-Clipboard` (PowerShell) | ✅ Capturado |
| Historial de impresión | `wevtutil` (Microsoft-Windows-PrintService) | ✅ Capturado |
| Ejecutables sin firma | PowerShell (verificación digital) | ✅ Revisado (sin hallazgos) |

---

## 3. Resumen de herramientas

La adquisición combinó herramientas de tres categorías:

- **Nativas de Windows**: PowerShell, `reg.exe`, `robocopy.exe`, `wevtutil.exe`, `manage-bde.exe`, `netstat`, `ipconfig`, `sc`, `schtasks`, `tasklist`, `set`, `net share`.
- **Sysinternals**: `psinfo.exe` (estadísticas del kernel), `autorunsc64.exe` (persistencia).
- **Terceros especializadas**: **DumpIt/Comae** (volcado de RAM), **NirSoft** (`LastActivityView`, `ExecutedProgramsList`), **Zimmerman Tools** (`MFTECmd` para extracción de MFT).

---

## 4. Implicaciones forenses

1. **Memoria RAM como fuente primaria de evidencia volátil** — La captura con DumpIt permite analizar procesos en ejecución, conexiones de red activas, código inyectado y artefactos efímeros que no persisten en disco. Su hash SHA256 garantiza la integridad desde el momento de adquisición.

2. **El registro de Windows como repositorio de actividad del sistema** — Los hives exportados (SYSTEM, SOFTWARE, SAM, SECURITY, DEFAULT) contienen información de cuentas de usuario, claves de persistencia (Run, RunOnce), configuraciones de red y políticas de seguridad. Su análisis permite reconstruir el estado del sistema y detectar modificaciones no autorizadas.

3. **La MFT y el Prefetch como generadores de línea de tiempo** — La MFT completa en CSV y los archivos Prefetch (.pf) ofrecen una secuencia temporal de creación, modificación y ejecución de archivos. Crucial para determinar *cuándo* y *qué* se ejecutó en el sistema, especialmente ante sospecha de ejecución de malware.

4. **Los logs de eventos (.evtx) como registro de operaciones** — Los registros de seguridad, sistema y aplicaciones documentan inicios de sesión, instalaciones de software, errores críticos y eventos de auditoría. El historial de impresión (Microsoft-Windows-PrintService) añade una capa adicional de rastreo de actividad.

5. **La persistencia como indicador de compromiso** — La exportación de Autoruns y tareas programadas permite identificar mecanismos de autoarranque que podrían indicar presencia de malware o software no autorizado configurado para ejecutarse en cada inicio del sistema.

6. **El historial de navegadores y comandos como evidencia de intención** — Las bases de datos SQLite de Chrome/Edge y el historial de PowerShell (`ConsoleHost_history.txt`) revelan las acciones realizadas por el usuario, sitios visitados, comandos ejecutados y posibles intentos de ocultación o limpieza de rastros.

---

## 5. Habilidades demostradas

- **Adquisición forense en vivo**: Captura de memoria volátil y artefactos del sistema sin comprometer la integridad de la evidencia.
- **Automatización de recolección**: Diseño y ejecución de scripts batch para la captura sistemática de 25+ artefactos.
- **Aplicación de la Order of Volatility (RFC 3227)**: Priorización correcta de la adquisición desde la evidencia más volátil a la menos volátil.
- **Preservación de cadena de custodia**: Generación de hashes SHA256 y documentación detallada de cada paso del proceso.
- **Uso de herramientas forenses especializadas**: Empleo de DumpIt, MFTECmd, Autoruns, NirSoft y utilidades Sysinternals.
- **Documentación forense**: Redacción de informes técnicos y hallazgos con rigor metodológico y protección de datos sensibles.
