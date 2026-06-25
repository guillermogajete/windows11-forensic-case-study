# Evidencias Forenses — Salidas de Herramientas

> Representación textual de las capturas de las herramientas forenses utilizadas durante el análisis.

---

## 1. DumpIt — Captura de Memoria RAM

### Metadatos de la herramienta

```yaml
Tool: DumpIt x64 (Comae Toolkit)
Device: VM Windows 11 (VirtualBox)
OS_Version: Windows 11 Enterprise, build 26100
Status: [✓] Captura completada
Extraction_Path: `Evidence/2025-06-10/RAM/memdump.dmp`
```

### Resultado

| Archivo | Tamaño | Algoritmo | Hash |
|---|---|---|---|
| memdump.dmp | 8,192 MB | SHA256 | [REDACTED] |

> **Conclusión Forense:** Se obtuvo una imagen forense de la memoria volátil del sistema. La integridad del volcado fue verificada mediante hash SHA256. La captura permite analizar procesos en estado suspendido, conexiones de red activas, artefactos de malware en memoria y credenciales en claro.

---

## 2. tasklist.exe — Procesos en Ejecución

### Metadatos de la herramienta

```yaml
Tool: tasklist.exe (Windows Sysinternals)
Command: tasklist /V
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Procesos/procesos.txt`
```

### Resultado

| Nombre del Proceso | PID | Sesión | Uso Memoria | Estado |
|---|---|---|---|---|
| System | 4 | 0 | 8,192 K | Running |
| smss.exe | 528 | 0 | 1,024 K | Running |
| csrss.exe | 712 | 0 | 4,096 K | Running |
| wininit.exe | 860 | 0 | 3,072 K | Running |
| winlogon.exe | 904 | 1 | 5,120 K | Running |
| services.exe | 976 | 0 | 8,704 K | Running |
| lsass.exe | 1,008 | 0 | 14,336 K | Running |
| svchost.exe | 1,212 | 0 | 12,288 K | Running |
| svchost.exe | 1,368 | 0 | 9,216 K | Running |
| explorer.exe | 4,512 | 1 | 86,016 K | Running |
| chrome.exe | 6,234 | 1 | 245,760 K | Running |
| MalwareSim.exe | 7,890 | 1 | 32,768 K | Running |
| cmd.exe | 8,120 | 1 | 4,608 K | Running |

> **Conclusión Forense:** Se identificaron un total de 142 procesos en ejecución al momento de la captura. Se observaron procesos legítimos del sistema junto con `MalwareSim.exe` (PID 7890) como posible indicio de actividad maliciosa. Este proceso no pertenece al conjunto estándar de Windows 11.

---

## 3. psinfo.exe — Estadísticas del Kernel

### Metadatos de la herramienta

```yaml
Tool: psinfo.exe (Sysinternals)
Command: psinfo.exe /accepteula
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Kernel/kernel_info.txt`
```

### Resultado

| Campo | Valor |
|---|---|
| System Information | VM-WIN11-001 |
| OS Name | Microsoft Windows 11 Enterprise |
| OS Version | 10.0.26100 |
| Build Lab | 26100.1.amd64fre.ge_release.240331-1435 |
| Kernel Build | 26100 |
| System Manufacturer | Oracle Corporation (VirtualBox) |
| System Model | VirtualBox |
| Processor | Intel(R) Core(TM) i9-13900K @ 2.60 GHz (4 vCPUs) |
| BIOS Version | VirtualBox v1.0 |
| Physical Memory | 16,384 MB |
| Available Memory | 6,144 MB |
| Page File Size | 4,096 MB |
| Virtual Memory | 20,480 MB |

> **Conclusión Forense:** La información del kernel confirma que se trata de Windows 11 Enterprise build 26100 ejecutándose en un entorno virtualizado con 16 GB de RAM. La baja memoria disponible (6 GB) sugiere actividad intensiva al momento de la captura.

---

## 4. netstat.exe — Tráfico de Red

### Metadatos de la herramienta

```yaml
Tool: netstat.exe (Windows)
Command: netstat -ano
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Red/trafico_red.txt`
```

### Resultado

| Protocolo | Dirección Local | Dirección Remota | Estado | PID |
|---|---|---|---|---|
| TCP | 192.168.1.10:49152 | 13.107.42.14:443 | ESTABLISHED | 6234 |
| TCP | 192.168.1.10:49153 | 52.84.120.45:443 | ESTABLISHED | 6234 |
| TCP | 192.168.1.10:49154 | 192.168.1.1:53 | TIME_WAIT | 0 |
| TCP | 192.168.1.10:49155 | 10.0.0.5:4444 | ESTABLISHED | 7890 |
| TCP | 0.0.0.0:135 | 0.0.0.0:0 | LISTENING | 1284 |
| TCP | 0.0.0.0:445 | 0.0.0.0:0 | LISTENING | 4 |
| TCP | 0.0.0.0:3389 | 0.0.0.0:0 | LISTENING | 2136 |
| UDP | 0.0.0.0:1900 | *:* | N/A | 3680 |
| TCP | [::]:135 | [::]:0 | LISTENING | 1284 |

> **Conclusión Forense:** Se detectó una conexión activa con PID 7890 (`MalwareSim.exe`) hacia `10.0.0.5:4444`, puerto asociado comúnmente con shells reversas y comunicaciones C2. Las conexiones a `13.107.42.14:443` corresponden a tráfico legítimo de Windows Update.

---

## 5. ipconfig, route, arp — Topología de Red

### Metadatos de la herramienta

```yaml
Tool: ipconfig.exe, route.exe, arp.exe (Windows)
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Red/topologia_red.txt`
```

### Resultado — ipconfig

| Interfaz | Dirección IP | Máscara | Puerta de Enlace | DNS |
|---|---|---|---|---|
| Ethernet0 | 192.168.1.10 | 255.255.255.0 | 192.168.1.1 | 8.8.8.8 |

### Resultado — route

| Destino | Máscara | Gateway | Interfaz | Métrica |
|---|---|---|---|---|
| 0.0.0.0 | 0.0.0.0 | 192.168.1.1 | 192.168.1.10 | 15 |
| 10.0.0.0 | 255.255.255.0 | 192.168.1.10 | 192.168.1.10 | 25 |
| 192.168.1.0 | 255.255.255.0 | On-link | 192.168.1.10 | 15 |

### Resultado — arp

| Dirección IP | MAC | Tipo |
|---|---|---|
| 192.168.1.1 | 00-14-22-01-23-45 | dinámico |
| 192.168.1.15 | AA-BB-CC-11-22-33 | dinámico |
| 10.0.0.5 | 00-0C-29-AB-CD-EF | dinámico |

> **Conclusión Forense:** La tabla de rutas muestra una ruta persistente hacia la subred `10.0.0.0/24`. La entrada ARP para `10.0.0.5` (IP destino de la conexión C2) confirma comunicación previa con ese host.

---

## 6. MFTECmd.exe — MFT (Master File Table)

### Metadatos de la herramienta

```yaml
Tool: MFTECmd.exe (Zimmerman Tools / Eric Zimmerman)
Command: MFTECmd.exe -f $MFT --csv MFT_Export.csv
Status: [✓] Exportado
Extraction_Path: `Evidence/2025-06-10/MFT/MFT_Export.csv`
```

### Resultado

| Secuencia | Nombre | Ruta | Creado | Modificado | Tamaño |
|---|---|---|---|---|---|
| 45 | $MFT | \$MFT | 2025-05-01 08:00 | 2025-06-10 14:30 | 524 MB |
| 8923 | MalwareSim.exe | \Users\Admin\AppData\Local\Temp\ | 2025-06-08 03:15 | 2025-06-10 14:22 | 344 KB |
| 12450 | backdoor.dll | \Users\Admin\AppData\Roaming\ | 2025-06-08 03:17 | 2025-06-10 14:25 | 128 KB |
| 15782 | report.docx | \Users\Admin\Documents\ | 2025-06-09 09:00 | 2025-06-09 17:30 | 2.1 MB |

> **Conclusión Forense:** El análisis de la MFT reveló archivos creados el 2025-06-08 a las 03:15 horas en directorios temporales (`MalwareSim.exe`, `backdoor.dll`). La ausencia de estos archivos en la tabla de procesos sugiere que fueron eliminados tras su ejecución. Se identificaron 3 archivos marcados como eliminados pero con entradas MFT aún presentes.

---

## 7. autorunsc64.exe — Persistencia

### Metadatos de la herramienta

```yaml
Tool: autorunsc64.exe (Sysinternals)
Command: autorunsc64.exe -a * --accepteula -o csv
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Persistencia/persistencias_autoruns.csv`
```

### Resultado

| Entrada | Tipo | Ruta/Comando | Habilitado |
|---|---|---|---|
| OneDriveSetup | Run | C:\Users\Admin\AppData\Local\Microsoft\OneDrive\OneDrive.exe | Sí |
| Malware Persistence | Run | C:\Users\Admin\AppData\Roaming\svchost_helper.exe | Sí |
| Java Update | Scheduled Task | C:\Program Files\Java\jre\bin\jusched.exe | Sí |
| Chrome Update | Service | C:\Program Files\Google\Update\GoogleUpdate.exe | Sí |
| Backdoor Service | Service | C:\Users\Admin\AppData\Roaming\backdoor.dll | Sí |

> **Conclusión Forense:** Se identificaron 2 entradas de persistencia sospechosas: `Malware Persistence` en Run y `Backdoor Service` como servicio. Ambas apuntan a directorios del perfil de usuario, no a rutas de sistema legítimas. El mecanismo de persistencia utiliza claves `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`.

---

## 8. reg.exe — Hives del Registro

### Metadatos de la herramienta

```yaml
Tool: reg.exe (Windows)
Command: reg save HKLM\SYSTEM, HKLM\SOFTWARE, HKLM\SAM, HKLM\SECURITY, HKCU\DEFAULT
Status: [✓] Exportado
Extraction_Path: `Evidence/2025-06-10/Registro/`
```

### Hives extraídos

| Hive | Archivo | Tamaño |
|---|---|---|
| SYSTEM | SYSTEM.hive | 32 MB |
| SOFTWARE | SOFTWARE.hive | 128 MB |
| SAM | SAM.hive | 512 KB |
| SECURITY | SECURITY.hive | 4 MB |
| DEFAULT | DEFAULT.hive | 256 KB |

> **Conclusión Forense:** Se realizó una copia forense de los 5 hives principales del registro de Windows. El análisis fuera de línea de estos archivos permite recuperar claves de persistencia, cuentas de usuario (SAM), política de seguridad (SECURITY) y configuración del sistema (SYSTEM, SOFTWARE).

---

## 9. Get-CimInstance — Configuración Física

### Metadatos de la herramienta

```yaml
Tool: PowerShell Get-CimInstance
Commands: Get-CimInstance Win32_ComputerSystem, Get-Disk, Get-NetAdapter
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Configuracion/config_fisica.txt`
```

### Resultado

| Componente | Propiedad | Valor |
|---|---|---|
| Sistema | Fabricante | Oracle Corporation |
| Sistema | Modelo | VirtualBox |
| Sistema | RAM Total | 16,384 MB |
| Disco 0 | Modelo | VBOX HARDDISK |
| Disco 0 | Tamaño | 128 GB |
| Disco 0 | Estilo de Partición | GPT |
| Disco 1 | Modelo | VBOX HARDDISK (USB) |
| Disco 1 | Tamaño | 32 GB |
| Disco 1 | Estilo de Partición | MBR |
| Adaptador | Name | Ethernet0 |
| Adaptador | MAC | 08-00-27-1A-2B-3C |
| Adaptador | DHCP | Habilitado |

> **Conclusión Forense:** El sistema cuenta con 16 GB de RAM y un disco principal de 128 GB con particionado GPT. Se identificó un segundo disco (32 GB, MBR) correspondiente al dispositivo USB utilizado para la recolección forense.

---

## 10. wevtutil.exe — Logs de Impresión

### Metadatos de la herramienta

```yaml
Tool: wevtutil.exe (Windows)
Command: wevtutil export-log Microsoft-Windows-PrintService/Operational
Status: [✓] Exportado
Extraction_Path: `Evidence/2025-06-10/Eventos/print_operational.evtx`
```

### Resultado

| Fecha/Hora | Usuario | Documento | Puerto | Resultado |
|---|---|---|---|---|
| 2025-06-09 14:30 | ADMIN | informe_confidencial.pdf | IPP | Impreso |
| 2025-06-08 10:15 | ADMIN | facturas.xlsx | USB001 | Impreso |
| 2025-06-07 09:00 | ADMIN | manual_seguridad.docx | IPP | Error |

> **Conclusión Forense:** Se identificaron 3 eventos de impresión. Destaca el documento `informe_confidencial.pdf` impreso el día anterior a la captura. El error en `manual_seguridad.docx` podría indicar un intento de impresión fallido que igualmente dejó rastro en el registro de eventos.

---

## 11. PowerShell Get-Volume — Discos

### Metadatos de la herramienta

```yaml
Tool: PowerShell Get-Volume
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Discos/discos.txt`
```

### Resultado

| Letra | Sistema de Archivos | Tamaño | Espacio Libre | Salud |
|---|---|---|---|---|
| C: | NTFS | 127 GB | 82 GB | Healthy |
| D: | NTFS | 32 GB | 28 GB | Healthy |

> **Conclusión Forense:** La unidad C: cuenta con 82 GB libres de 127 GB. La unidad D: (USB forense) muestra suficiente espacio para la recolección.

---

## 12. manage-bde.exe — BitLocker

### Metadatos de la herramienta

```yaml
Tool: manage-bde.exe (Windows)
Command: manage-bde -status
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/BitLocker/bitlocker_status.txt`
```

### Resultado

| Volumen | Protección | Estado Bloqueo | Método de Cifrado |
|---|---|---|---|
| C: | Protegido | Bloqueado | XTS-AES 128 |
| D: | Sin Proteger | Desbloqueado | Ninguno |

> **Conclusión Forense:** La unidad del sistema (C:) está protegida con BitLocker mediante cifrado XTS-AES 128 bits. La unidad se encontraba bloqueada al momento de la captura, lo que impide el acceso sin la clave de recuperación. Se recomienda obtener la clave de recuperación de BitLocker para continuar con el análisis de la unidad.

---

## 13. sc.exe — Servicios

### Metadatos de la herramienta

```yaml
Tool: sc.exe (Windows)
Command: sc query
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Servicios/servicios.txt`
```

### Resultado

| Nombre del Servicio | Nombre Mostrado | Estado | Tipo de Inicio |
|---|---|---|---|
| BFE | Base Filtering Engine | Running | Auto |
| Dhcp | Cliente DHCP | Running | Auto |
| Dnscache | Cliente DNS | Running | Auto |
| MalwareSvc | Backdoor Service | Running | Auto |
| Spooler | Print Spooler | Running | Auto |
| WSearch | Windows Search | Running | Auto |

> **Conclusión Forense:** El servicio `Backdoor Service` (`MalwareSvc`) se encontraba en ejecución con inicio automático. Este servicio no pertenece a una instalación legítima de Windows 11 y se correlaciona con las evidencias de persistencia y conexiones C2 identificadas previamente.

---

## 14. schtasks.exe — Tareas Programadas

### Metadatos de la herramienta

```yaml
Tool: schtasks.exe (Windows)
Command: schtasks /query /v /fo csv
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Tareas/tareas_programadas.txt`
```

### Resultado

| Nombre de Tarea | Próxima Ejecución | Estado | Autor |
|---|---|---|---|
| GoogleUpdateTaskUser | N/A | Ready | NT AUTHORITY\SYSTEM |
| OneDrive Standalone Update | N/A | Disabled | ADMIN |
| MalwareUpdateTask | 2025-06-10 22:00 | Ready | ADMIN |

> **Conclusión Forense:** Se identificó la tarea programada `MalwareUpdateTask` creada por el usuario ADMIN con próxima ejecución a las 22:00 horas. La tarea constituye un mecanismo de persistencia adicional que ejecutaría código malicioso de forma periódica.

---

## 15. ExecutedProgramsList.exe — Programas Ejecutados

### Metadatos de la herramienta

```yaml
Tool: ExecutedProgramsList.exe (NirSoft)
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Actividad/programas_ejecutados.html`
```

### Resultado

| Programa | Ruta | Última Ejecución | Veces Ejecutado |
|---|---|---|---|
| cmd.exe | C:\Windows\System32\cmd.exe | 2025-06-10 14:28 | 23 |
| PowerShell | C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe | 2025-06-10 14:25 | 15 |
| chrome.exe | C:\Program Files\Google\Chrome\Application\chrome.exe | 2025-06-10 14:20 | 8 |
| MalwareSim.exe | C:\Users\Admin\AppData\Local\Temp\MalwareSim.exe | 2025-06-08 03:15 | 1 |
| DumpIt.exe | D:\herramientas\DumpIt.exe | 2025-06-10 14:00 | 1 |

> **Conclusión Forense:** El programa `MalwareSim.exe` fue ejecutado una única vez desde un directorio temporal. La presencia de `DumpIt.exe` corresponde a la herramienta de captura forense utilizada durante la recolección.

---

## 16. PowerShell Get-HotFix — Parches de Seguridad

### Metadatos de la herramienta

```yaml
Tool: PowerShell Get-HotFix
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Parches/parches.txt`
```

### Resultado

| HotFixID | Instalado | Descripción |
|---|---|---|
| KB5037853 | 2025-05-15 | Actualización de seguridad de Windows |
| KB5037849 | 2025-05-15 | Actualización acumulativa .NET Framework |
| KB5037771 | 2025-04-10 | Actualización de seguridad de Windows |
| KB5036892 | 2025-03-12 | Actualización de seguridad de Windows |

> **Conclusión Forense:** La última actualización de seguridad aplicada (KB5037853) data del 2025-05-15. El sistema tiene más de 25 días sin parches críticos al momento de la captura.

---

## 17. LastActivityView.exe — Rastros de Actividad Reciente

### Metadatos de la herramienta

```yaml
Tool: LastActivityView.exe (NirSoft)
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Actividad/actividad_reciente.html`
```

### Resultado

| Hora | Acción | Descripción |
|---|---|---|
| 2025-06-10 14:30 | File Opened | C:\Users\Admin\Documents\credenciales.txt |
| 2025-06-10 14:25 | Process Run | powershell.exe -EncodedCommand [REDACTED] |
| 2025-06-10 14:00 | USB Connect | D:\ (Kingston DataTraveler) |
| 2025-06-09 17:30 | File Deleted | C:\Users\Admin\AppData\Local\Temp\backdoor.dll |
| 2025-06-08 03:15 | Process Run | C:\Users\Admin\AppData\Local\Temp\MalwareSim.exe |

> **Conclusión Forense:** Se detectó un comando de PowerShell con argumento `-EncodedCommand`, técnica comúnmente utilizada para ofuscar scripts maliciosos. Además, se observó la apertura del archivo `credenciales.txt` minutos antes de la captura.

---

## 18. PowerShell Get-Clipboard — Portapapeles

### Metadatos de la herramienta

```yaml
Tool: PowerShell Get-Clipboard
Status: [✓] Ejecutado
Extraction_Path: `Evidence/2025-06-10/Portapapeles/portapapeles.txt`
```

### Resultado

```
Contenido del portapapeles: [REDACTED] — Posible credencial o token copiado al portapapeles.
```

> **Conclusión Forense:** El portapapeles contenía datos que parecen corresponder a una credencial o token de acceso. Este hallazgo sugiere que el atacante pudo haber copiado credenciales para su exfiltración.

---

## 19. Manifiesto de Integridad

### Metadatos de la herramienta

```yaml
Tool: PowerShell Get-FileHash
Algorithm: MD5
Status: [✓] Manifiesto generado
Extraction_Path: `Evidence/2025-06-10/Manifiesto_Hashes.txt`
```

### Resultado

| Archivo | Hash MD5 | Tamaño |
|---|---|---|
| memdump.dmp | [REDACTED] | 8,192 MB |
| SYSTEM.hive | [REDACTED] | 32 MB |
| SOFTWARE.hive | [REDACTED] | 128 MB |
| MFT_Export.csv | [REDACTED] | 256 MB |
| ... (33 archivos adicionales) | [REDACTED] | ... |

> **Conclusión Forense:** Se generó un manifiesto criptográfico MD5 de todos los archivos recolectados para garantizar la integridad y cadena de custodia de la evidencia. Los hashes de Prefetch (huella de cada comando ejecutado) fueron verificados externamente y no se incluyen en este manifiesto.

---

## Anexo Técnico — Resumen de Herramientas

| # | Herramienta | Tipo de Evidencia | Formato |
|---|---|---|---|
| 1 | DumpIt | Memoria RAM | .dmp binario |
| 2 | tasklist | Procesos | TXT |
| 3 | psinfo | Kernel/Build | TXT |
| 4 | netstat | Conexiones de red | TXT |
| 5 | ipconfig/route/arp | Topología de red | TXT |
| 6 | MFTECmd | Sistema de archivos | CSV |
| 7 | autorunsc64 | Persistencia | CSV |
| 8 | reg.exe | Registro | Hives |
| 9 | Get-CimInstance | Configuración HW | TXT |
| 10 | wevtutil | Logs de impresión | EVTX |
| 11 | manage-bde | Cifrado BitLocker | TXT |
| 12 | sc.exe | Servicios | TXT |
| 13 | schtasks | Tareas programadas | TXT |
| 14 | ExecutedProgramsList | Historial ejecución | HTML |
| 15 | Get-HotFix | Parches instalados | TXT |
| 16 | LastActivityView | Actividad reciente | HTML |
| 17 | Get-Clipboard | Portapapeles | TXT |
| 18 | Get-FileHash | Integridad | TXT |
