# Informe de Análisis Forense — Windows 11 Enterprise

| Campo | Valor |
|---|---|
| **Caso** | Caso_Windows11 |
| **Examinador** | Guillermo Cañavate Gajete |
| **Dispositivo** | Máquina Virtual Windows 11 (VirtualBox) |
| **Sistema Operativo** | Windows 11 Enterprise — build 26100 |
| **Fecha de adquisición** | 13/05/2026 |
| **Herramienta de adquisición** | Script Batch `recoleccion2.2.bat` |
| **Tipo de análisis** | Live forensic acquisition (portable, sin instalación en el sistema objetivo) |

---

## 1. Adquisición de la Evidencia

El script `recoleccion2.2.bat` (434 líneas, ejecutado como Administrador) automatiza la captura de más de 25 evidencias forenses desde una memoria USB protegida en modo solo lectura. Al iniciar, solicita la letra de la unidad de evidencia (ej. `F:`) y genera una carpeta con formato `Evidence/{YYYYMMDD_HHMM}` para albergar todos los artefactos.

El script implementa un **mecanismo de System32 portable**: intenta ejecutar los binarios nativos de Windows desde `USB_FORENSE\System32` y, si no existen, recurre automáticamente a `%SystemRoot%\System32` del sistema. Esto permite operar incluso si el sistema objetivo está comprometido.

Se genera un manifiesto de hashes MD5 de todos los archivos recolectados (`Manifiesto_Hashes.txt`) al finalizar la adquisición.

**Conclusión:** La adquisición sigue buenas prácticas forenses: ejecución desde medio externo, carpetas con sello temporal, herramientas portables, y verificación criptográfica posterior.

---

## 2. Captura de Memoria Volátil (RAM)

Se utilizó **DumpIt x64** (Comae-Toolkit) para obtener un volcado completo de la memoria RAM.

### 2.1 Procedimiento

1. Copia del binario DumpIt.exe a la unidad de evidencia (`F:\Evidence\...\RAM\`) para evadir bloqueos de drivers en VirtualBox.
2. Ejecución silenciosa con los parámetros `/quiet /output memdump.dmp` mediante `start /wait`, lo que fuerza al script a esperar la finalización del volcado antes de continuar.
3. Eliminación del ejecutable copiado, dejando únicamente `memdump.dmp` como evidencia.
4. Generación de hash SHA-256 del volcado (`hashes.txt`).

**Conclusión:** Se obtuvo un volcado de memoria completo sin modificar el disco `C:`. La copia previa del binario a la unidad de evidencia evita bloqueos típicos de entornos virtualizados.

---

## 3. Análisis de Procesos y Sistema

### 3.1 Procesos activos (`tasklist /V`)

Se ejecutó `tasklist.exe /V` con salida a `Processes/procesos.txt`. Este listado captura PID, nombre de sesión, uso de memoria y estado de todos los procesos en ejecución en el momento de la adquisición.

### 3.2 Estadísticas del kernel (`psinfo`)

`psinfo.exe` de Sysinternals recopiló información sobre el kernel: versión del SO, tipo de procesador, memoria física y virtual, y tiempo de actividad del sistema. Salida en `SystemInfo/kernel_info.txt`.

### 3.3 Archivos temporales

Se listaron recursivamente los directorios `C:\Windows\Temp` y `%TEMP%` (`Artifacts/archivos_temp.txt`). Los archivos temporales pueden contener restos de ejecuciones maliciosas, instalaciones o actividad de usuario.

### 3.4 Rastros del sistema de ficheros (LastActivityView)

**LastActivityView** (NirSoft) generó un reporte HTML (`Artifacts/actividad_reciente.html`) con la actividad reciente del sistema: ejecuciones de archivos, apertura de documentos, conexiones de red, y operaciones del explorador.

**Conclusión:** El conjunto de procesos, kernel, temporales y actividad reciente ofrece una fotografía completa del estado activo del sistema en el momento de la intervención.

---

## 4. Configuración del Sistema

### 4.1 Configuración física (CIM)

Mediante cmdlets de PowerShell (`Get-CimInstance`) se extrajo:

- Datos del sistema (`Win32_ComputerSystem`)
- Procesador: nombre, núcleos, procesadores lógicos
- Memoria física: capacidad, fabricante, número de parte
- Discos: número, nombre, tamaño, tipo de bus, particionado
- Adaptadores de red: nombre, descripción, estado, MAC, velocidad

Volcado a `SystemInfo/config_fisica.txt`.

### 4.2 Versión de Windows

Se obtuvo mediante `Get-CimInstance Win32_OperatingSystem` y la clave `HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion`:

- **OS Caption**: Windows 11 Enterprise
- **DisplayVersion**: 24H2 (build 26100)

Archivo: `SystemInfo/versionWindows_detalle.txt`.

### 4.3 Parches instalados

`Get-HotFix` exportó a `SystemInfo/parches.txt` el listado de actualizaciones instaladas con su identificador (HotFixID), descripción y fecha de instalación.

### 4.4 Variables de entorno

Comando `set` volcado a `SystemInfo/variables_entorno.txt`, incluyendo rutas de sistema, perfiles de usuario, y configuraciones de entorno del proceso.

**Conclusión:** La configuración física y lógica del sistema queda documentada, permitiendo identificar el hardware, la versión exacta del SO y el nivel de actualización.

---

## 5. Análisis de Red

### 5.1 Topología de red (`ipconfig`, `route`, `arp`)

Se ejecutaron secuencialmente:

- `ipconfig /all` — configuración de todas las interfaces de red (direcciones IP, gateway, DNS)
- `route print` — tabla de rutas activas
- `arp -a` — tabla ARP (asociaciones IP-MAC)

Salida conjunta en `Network/topologia_red.txt`.

### 5.2 Tráfico de red (`netstat -ano`)

`netstat -ano` volcó a `Network/trafico_red.txt` todas las conexiones activas y puertos en escucha, incluyendo PID del proceso asociado.

### 5.3 Carpetas compartidas (`net share`)

`net share` listó los recursos compartidos del sistema (`Network/carpetas_compartidas.txt`).

### 5.4 Archivo HOSTS

Se copió `%SystemRoot%\System32\drivers\etc\hosts` a `Network/hosts.txt` para su análisis.

**Conclusión:** La topología, conexiones activas, recursos compartidos y posibles redirecciones DNS quedan registrados, permitiendo identificar comunicaciones sospechosas o configuraciones anómalas.

---

## 6. Registro de Windows

### 6.1 Hives del registro (`reg save`)

Se extrajeron los cinco hives principales mediante `reg save HKLM\...`:

| Hive | Ruta en evidencia |
|---|---|
| `HKLM\SYSTEM` | `Registry/Hives/SYSTEM` |
| `HKLM\SOFTWARE` | `Registry/Hives/SOFTWARE` |
| `HKLM\SAM` | `Registry/Hives/SAM` |
| `HKLM\SECURITY` | `Registry/Hives/SECURITY` |
| `HKLM\DEFAULT` | `Registry/Hives/DEFAULT` |

### 6.2 Vistas lógicas exportadas (`reg export`)

Se exportaron en formato `.reg` las siguientes ramas:

| Vista | Archivo |
|---|---|
| `HKCU` (usuario actual) | `Registry/Export/HKCU_CurrentUser.reg` |
| `HKU` (todos los usuarios cargados) | `Registry/Export/HKU_AllUsers.reg` |
| `HKCR` (clases de archivo) | `Registry/Export/HKCR_FileClasses.reg` |
| `HKCC` (hardware actual) | `Registry/Export/HKCC_Hardware.reg` |

**Conclusión:** La extracción doble (hives físicos + exportación lógica) garantiza tanto la posibilidad de análisis offline con herramientas especializadas como la legibilidad directa del contenido.

---

## 7. Artefactos del Sistema de Archivos

### 7.1 MFT / MACE / ADS (MFTECmd)

Se intentó la extracción mediante **MFTECmd** (Zimmerman) con salida CSV a `Artifacts/MFT_Export`. Como fallback, se copió `C:\$MFT` directamente. Adicionalmente, **RawCopy64** realizó una copia forense con hash MD5 (`Artifacts/MFT_RawCopy_hash.txt`).

### 7.2 Prefetch

Se copió recursivamente `C:\Windows\Prefetch` a `Artifacts/Prefetch` mediante `robocopy`. Los archivos `.pf` permiten reconstruir la línea temporal de ejecución de programas.

### 7.3 Programas instalados y ejecutados

- **Programas instalados**: PowerShell consultó las claves `Uninstall` de `HKLM` (32 y 64 bits) con salida a `Artifacts/programas_instalados.txt`.
- **Programas ejecutados**: **ExecutedProgramsList** (NirSoft) generó `Artifacts/programas_ejecutados.html` con los programas lanzados por el usuario.

### 7.4 Historial de comandos

Se copió el historial de PowerShell desde `%APPDATA%\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt` a `Artifacts/powershell_history.txt`.

### 7.5 Servicios y tareas programadas

- `sc query` volcó todos los servicios del sistema (`SystemInfo/servicios.txt`).
- `schtasks /query /fo LIST` exportó las tareas programadas (`SystemInfo/tareas_programadas.txt`).

**Conclusión:** Los artefactos del sistema de archivos cubren desde la tabla maestra de ficheros (MFT) hasta los programas instalados y ejecutados, proporcionando una base sólida para el análisis temporal y de actividad.

---

## 8. Persistencia y Seguridad

### 8.1 Puntos de autoarranque (`autorunsc64`)

**autorunsc64.exe** (Sysinternals) escaneó todas las categorías de persistencia (`-a *`) y exportó los resultados en CSV a `SystemInfo/persistencias_autoruns.csv`, incluyendo entradas de registro, carpetas de inicio, servicios, drivers, tareas programadas, y más.

### 8.2 Volúmenes cifrados (BitLocker)

`manage-bde.exe -status` comprobó el estado de cifrado de todos los volúmenes, volcado a `SystemInfo/bitlocker_status.txt`.

### 8.3 Ejecutables no firmados

PowerShell recorrió `C:\Users` en busca de ejecutables y verificó su firma digital con `Get-AuthenticodeSignature`. Aquellos con estado distinto de `Valid` se registraron en `Artifacts/unsigned_executables.txt`.

### 8.4 Papelera de reciclaje

Se listó el contenido de `C:\$Recycle.Bin` con salida a `Artifacts/papelera.txt`.

**Conclusión:** El análisis de persistencia cubre mecanismos de autoarranque, cifrado, binarios no confiables y elementos eliminados, aspectos críticos para detectar malware o actividad maliciosa.

---

## 9. Actividad del Usuario

### 9.1 Historial y cookies de navegadores

Se copiaron las bases de datos de navegadores:

| Navegador | Historial | Cookies |
|---|---|---|
| Google Chrome | `Artifacts/Navegadores/Chrome_History` | `Artifacts/Navegadores/Chrome_Cookies` |
| Microsoft Edge | `Artifacts/Navegadores/Edge_History` | `Artifacts/Navegadores/Edge_Cookies` |

### 9.2 Últimas búsquedas y recientes

- Archivos recientes: copia de `%APPDATA%\Microsoft\Windows\Recent` a `Artifacts/Recientes/`.
- Búsquedas del explorador: exportación de la clave `WordWheelQuery` a `Registry/Export/Busquedas_Explorador.reg`.

### 9.3 Portapapeles

El cmdlet `Get-Clipboard` extrajo el contenido actual del portapapeles a `Artifacts/portapapeles.txt`.

### 9.4 Ficheros impresos

Se consultó el log de impresión del sistema mediante `wevtutil qe Microsoft-Windows-PrintService/Operational`, con salida a `Artifacts/ficheros_impresos.txt`.

### 9.5 Archivos PST/OST

Búsqueda recursiva de archivos `*.pst` y `*.ost` en `C:\Users` (`Artifacts/pst_ost.txt`), que contienen datos de buzones de correo de Outlook.

**Conclusión:** La actividad del usuario queda ampliamente documentada: navegación web, búsquedas, archivos recientes, impresiones y datos de correo electrónico.

---

## 10. Integridad de la Evidencia

### 10.1 Manifiesto de hashes MD5

Al finalizar la recolección, PowerShell generó un manifiesto (`Manifiesto_Hashes.txt`) con el hash MD5 de cada archivo recolectado (excluyendo el propio manifiesto). Este archivo permite verificar posteriormente que la evidencia no ha sido alterada.

### 10.2 Cadena de custodia documentada

La estructura de carpetas temporal (`Evidence/{YYYYMMDD_HHMM}`) proporciona un sello cronológico automático. El script registra cada paso en consola, y los archivos generados mantienen las marcas de tiempo originales del sistema.

### 10.3 Verificación de huellas en Prefetch

La copia de los archivos Prefetch permite cotejar las ejecuciones registradas en el sistema con los artefactos recolectados, estableciendo una línea de base de integridad operativa.

**Conclusión:** La evidencia está debidamente protegida y su integridad es verificable mediante el manifiesto de hashes y la estructura temporal.

---

## 11. Herramientas Utilizadas

| Herramienta | Versión | Propósito |
|---|---|---|
| DumpIt (Comae-Toolkit) | x64 | Volcado de memoria RAM |
| psinfo (Sysinternals) | — | Estadísticas del kernel y sistema |
| LastActivityView (NirSoft) | — | Actividad reciente del sistema de ficheros |
| ExecutedProgramsList (NirSoft) | — | Listado de programas ejecutados |
| MFTECmd (Zimmerman) | — | Extracción de MFT a CSV |
| RawCopy64 (Zimmerman) | — | Copia forense de $MFT con hash |
| autorunsc64 (Sysinternals) | — | Escaneo de puntos de persistencia |
| tcpvcon64 (Sysinternals) | — | Mapeo de conexiones por proceso (CSV) |
| certutil (Windows nativo) | — | Generación de hashes SHA256 |
| PowerShell / CIM (Windows nativo) | — | Configuración física, discos, parches, versión |
| reg.exe / sc.exe / schtasks.exe (Windows nativo) | — | Registro, servicios y tareas programadas |

---

## 12. Ficheros del Caso

| Ruta | Descripción |
|---|---|
| `README.md` | Pendiente de creación — documento de entrada al repositorio |
| `scripts/recoleccion2.2.bat` | Script principal de adquisición forense (434 líneas) |
| `teoria/` | Documentación teórica de apoyo |
| `evidencias/` | Carpeta contenedora de evidencias (no versionada según `.gitignore`) |
| `reporte_analisis_forense_windows11.md` | Este informe |
| `LICENSE` | Licencia MIT |
| `.gitignore` | Exclusiones para archivos de evidencia y temporales |

---

## Resumen Ejecutivo

La adquisición forense sobre la máquina virtual Windows 11 Enterprise (build 26100) se realizó el 13/05/2026 mediante el script `recoleccion2.2.bat` desde un USB protegido, sin instalar software en el sistema objetivo. Se capturaron más de 25 evidencias distribuidas en las categorías de memoria volátil (RAM), procesos, red, registro, sistema de archivos, artefactos de usuario, persistencia y logs de eventos. El volcado de RAM se obtuvo con DumpIt x64 mediante un workaround que evita bloqueos típicos de VirtualBox. Todas las evidencias fueron sometidas a un manifiesto de integridad criptográfica (MD5/SHA256) al finalizar la recolección.

**Examinador:** Guillermo Cañavate Gajete  
**Fecha del informe:** 13/05/2026  
**Firma digital:** *(pendiente)*
