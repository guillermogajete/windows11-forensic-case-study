# Metodología Forense Aplicada

> Proceso estructurado seguido para la recolección forense en vivo sobre Windows 11 Enterprise (build 26100) mediante script Batch `recoleccion2.2.bat`. Se prioriza el **Order of Volatility** (RFC 3227) y la mínima alteración del sistema.

---

## Fase 1: Preparación del Entorno
**Objetivo:** Configurar el USB forense con System32 portable y herramientas.

| Paso | Acción | Herramienta |
|---|---|---|
| 1.1 | Formatear USB como NTFS y etiquetar como `FORENSIC` | DiskPart |
| 1.2 | Copiar System32 portable (cmd.exe, reg.exe, etc.) | robocopy.exe |
| 1.3 | Desplegar herramientas forenses en directorio `Tools\` | Explotador de archivos |
| 1.4 | Montar unidad de evidencia externa para volcado | Configuración manual |
| 1.5 | Configurar variable `CasoTag` y `EvidenciaDrive` | script Batch |

> La unidad de evidencia debe ser distinta del USB de herramientas para evitar contaminación cruzada.

---

## Fase 2: Adquisición de Evidencia Volátil (RAM + Procesos)
**Objetivo:** Capturar datos volátiles siguiendo el Order of Volatility (RFC 3227).

| Paso | Acción | Herramienta |
|---|---|---|
| 2.1 | Capturar volcado de memoria RAM completo | DumpIt (Comae Toolkit) |
| 2.2 | Listar procesos activos con PID, sesión y uso de memoria | tasklist.exe /v |
| 2.3 | Listar servicios en ejecución y su estado | tasklist.exe /svc |
| 2.4 | Capturar conexiones de red activas y puertos en escucha | netstat.exe -ano |
| 2.5 | Registrar sockets y estado TCP/UDP | netstat.exe -anop TCP, UDP |

> **Técnica:** DumpIt se ejecuta en modo autómata sin confirmación. Dado que DumpIt escribe el volcado a la carpeta de trabajo por defecto, se aplica un **workaround**: tras la captura, el script copia el archivo `.raw` a la unidad de evidencia y lo elimina del origen para mantener el medio de arranque limpio.

---

## Fase 3: Recolección del Sistema (Kernel, Configuración, Discos)
**Objetivo:** Obtener configuración del sistema, kernel, discos y versiones.

| Paso | Acción | Herramienta |
|---|---|---|
| 3.1 | Capturar estadísticas del kernel y versión del SO | psinfo.exe -s -d |
| 3.2 | Listar discos lógicos, tamaño y espacio libre | wmic logicaldisk |
| 3.3 | Obtener versión de Windows, build, edición | PowerShell: Get-ComputerInfo |
| 3.4 | Consultar parches instalados (QFE/Updates) | wmic qfe list |
| 3.5 | Recopilar variables de entorno del sistema | reg / set |
| 3.6 | Obtener fecha/hora del sistema y zona horaria | PowerShell: Get-TimeZone |
| 3.7 | Capturar información del hardware (CPU, RAM total) | msinfo32 / wmic |

---

## Fase 4: Recolección de Red (Topología, Tráfico, Conexiones)
**Objetivo:** Capturar el estado de red del sistema.

| Paso | Acción | Herramienta |
|---|---|---|
| 4.1 | Listar configuración de interfaces IP | ipconfig.exe /all |
| 4.2 | Obtener tabla de enrutamiento | route.exe print |
| 4.3 | Listar caché ARP | arp.exe -a |
| 4.4 | Mostrar conexiones activas y puertos | netstat.exe -bno |
| 4.5 | Consultar estadísticas de interfaz de red | netstat.exe -e -s |
| 4.6 | Listar conexiones de red compartidas | net.exe view / net.exe use |
| 4.7 | Capturar nombre de dominio y DNS | nslookup / ipconfig /displaydns |

---

## Fase 5: Extracción del Registro de Windows
**Objetivo:** Copiar hives del registro sin alterar los originales.

| Paso | Acción | Herramienta |
|---|---|---|
| 5.1 | Exportar hive SYSTEM | reg.exe save HKLM\SYSTEM |
| 5.2 | Exportar hive SOFTWARE | reg.exe save HKLM\SOFTWARE |
| 5.3 | Exportar hive SAM | reg.exe save HKLM\SAM |
| 5.4 | Exportar hive SECURITY | reg.exe save HKLM\SECURITY |
| 5.5 | Exportar hive DEFAULT | reg.exe save HKU\.DEFAULT |
| 5.6 | Exportar hive NTUSER.DAT de cada usuario | reg.exe save HKCU |

> **Técnica — reg save vs reg export:** `reg save` copia los archivos físicos del registro (hives en `%SystemRoot%\System32\config\`) preservando la estructura binaria exacta, incluyendo datos eliminados lógicamente aún presentes en el archivo. `reg export` genera un archivo de texto con las vistas lógicas, perdiendo metadatos de carcasas (slack space del registro) y datos borrados. Se usa `reg save` como estándar forense; `reg export` solo como respaldo complementario.

---

## Fase 6: Recolección de Artefactos del Sistema de Archivos
**Objetivo:** Capturar MFT, Prefetch, logs, programas y artefactos de navegadores.

| Paso | Acción | Herramienta |
|---|---|---|
| 6.1 | Extraer Master File Table (MFT) en bruto | MFTECmd.exe |
| 6.2 | Copiar archivos Prefetch (`C:\Windows\Prefetch\*.pf`) | robocopy.exe |
| 6.3 | Recopilar archivos temporales del sistema | robocopy.exe |
| 6.4 | Capturar archivos de logs de Windows | wevtutil.exe epl |
| 6.5 | Listar programas instalados (Uninstall registry) | reg.exe query HKLM\SOFTWARE |
| 6.6 | Capturar historial de comandos (ConsoleHost_history) | PowerShell: Get-Content |
| 6.7 | Recuperar archivos de navegadores (historial, cookies) | robocopy.exe |
| 6.8 | Copiar archivos de papelera de reciclaje | robocopy.exe / robocopy.exe \$Recycle.Bin |

---

## Fase 7: Análisis de Persistencia y Seguridad
**Objetivo:** Identificar puntos de autoarranque, cifrado y ejecutables no firmados.

| Paso | Acción | Herramienta |
|---|---|---|
| 7.1 | Listar puntos de persistencia (Run, RunOnce, Startup) | autorunsc64.exe -a -c |
| 7.2 | Listar servicios configurados como autoarranque | wmic service list |
| 7.3 | Enumerar tareas programadas | schtasks.exe /query /v |
| 7.4 | Verificar estado de BitLocker en volúmenes | manage-bde.exe -status |
| 7.5 | Identificar archivos no firmados ejecutables | PowerShell: Get-AuthenticodeSignature |
| 7.6 | Examinar archivo HOSTS | type C:\Windows\System32\drivers\etc\hosts |
| 7.7 | Listar carpetas compartidas | net.exe share |

---

## Fase 8: Actividad del Usuario
**Objetivo:** Recuperar rastros de actividad del usuario.

| Paso | Acción | Herramienta |
|---|---|---|
| 8.1 | Extraer actividad reciente (archivos abiertos, ejecutados) | LastActivityView.exe |
| 8.2 | Listar programas ejecutados recientemente | ExecutedProgramsList.exe |
| 8.3 | Capturar contenido del portapapeles | PowerShell: Get-Clipboard |
| 8.4 | Consultar búsquedas recientes de Windows | reg.exe query |
| 8.5 | Capturar historial de impresión | wevtutil.exe epl |
| 8.6 | Capturar archivos PST/OST (Outlook) | robocopy.exe |

---

## Fase 9: Integridad y Cierre
**Objetivo:** Generar manifiesto de hashes y listado completo de archivos recolectados.

| Paso | Acción | Herramienta |
|---|---|---|
| 9.1 | Calcular hash SHA-256 de cada archivo recolectado | certutil.exe -hashfile SHA256 |
| 9.2 | Generar archivo `Manifiesto_Hashes.txt` | script Batch (redirección) |
| 9.3 | Generar listado completo de archivos con rutas y tamaños | dir /s /a |
| 9.4 | Verificar integridad del volcado de RAM | certutil.exe -hashfile SHA256 |
| 9.5 | Registrar fecha/hora de cierre de adquisición | script Batch >> Manifiesto |

> La cadena de custodia digital se sostiene sobre el manifiesto de hashes y la documentación de cada paso ejecutado. Cualquier alteración posterior será detectable por discrepancia de hash.

---

## Herramientas Utilizadas

| Herramienta | Versión | Uso en fases |
|---|---|---|
| DumpIt (Comae Toolkit) | x64 | Fase 2 |
| psinfo.exe | Sysinternals | Fase 3 |
| LastActivityView.exe | NirSoft | Fase 8 |
| ExecutedProgramsList.exe | NirSoft | Fase 8 |
| MFTECmd.exe | Zimmerman Tools | Fase 6 |
| autorunsc64.exe | Sysinternals | Fase 7 |
| robocopy.exe | Nativo Windows | Fases 1, 6, 8 |
| reg.exe | Nativo Windows | Fases 5, 6, 8 |
| wevtutil.exe | Nativo Windows | Fase 6, 8 |
| manage-bde.exe | Nativo Windows | Fase 7 |
| PowerShell | Nativo Windows | Fases 3, 6, 7, 8 |
| tasklist.exe | Nativo Windows | Fase 2 |
| netstat.exe | Nativo Windows | Fases 2, 4 |
| ipconfig.exe | Nativo Windows | Fase 4 |
| route.exe | Nativo Windows | Fase 4 |
| arp.exe | Nativo Windows | Fase 4 |
| net.exe | Nativo Windows | Fases 4, 7 |
| certutil.exe | Nativo Windows | Fase 9 |
| schtasks.exe | Nativo Windows | Fase 7 |
| wmic.exe | Nativo Windows | Fases 3, 7 |
| manage-bde.exe | Nativo Windows | Fase 7 |

---

## Referencias

- RFC 3227 — Guidelines for Evidence Collection and Archiving
- Principio de intercambio de Locard (todo contacto deja un rastro)
- Cadena de custodia digital — ISO/IEC 27037:2012
- NIST SP 800-86 — Guide to Integrating Forensic Techniques into Incident Response
- ACPO Good Practice Guide for Digital Evidence
