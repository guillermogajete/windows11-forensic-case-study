# Kit de Recolección Forense en Vivo — Windows 11

![Windows 11](https://img.shields.io/badge/OS-Windows%2011-0078D6?style=for-the-badge&logo=windows11)
![Batch](https://img.shields.io/badge/Script-Batch-4D4D4D?style=for-the-badge&logo=windowsterminal)
![NirSoft](https://img.shields.io/badge/Tool-NirSoft-0078D6?style=for-the-badge)
![Sysinternals](https://img.shields.io/badge/Tool-Sysinternals-0078D6?style=for-the-badge)
![Volatility](https://img.shields.io/badge/Tool-Volatility-0078D6?style=for-the-badge)

> Estudio forense sobre una máquina virtual Windows 11 Enterprise (build 26100) que documenta la adquisición, análisis y preservación de más de 25 artefactos digitales mediante técnicas de *Live Response*, siguiendo la Order of Volatility (RFC 3227). Realizado por **Guillermo Cañavate Gajete** el 13/05/2026.

---

## Índice

- [Descripción General](#descripción-general)
- [Objetivos](#objetivos)
- [Evidencias Adquiridas](#evidencias-adquiridas)
- [Hallazgos Clave](#hallazgos-clave)
- [Herramientas Utilizadas](#herramientas-utilizadas)
- [Estructura del Repositorio](#estructura-del-repositorio)
- [Metodología](#metodología)
- [Uso](#uso)
- [Licencia](#licencia)

---

## Descripción General

Este repositorio documenta un caso práctico de **recolección forense en vivo** sobre un sistema Windows 11 Enterprise (build 26100) ejecutado como máquina virtual en VirtualBox. La adquisición se realizó el 13/05/2026 utilizando un script batch automatizado (`recoleccion2.2.bat`) lanzado desde un USB protegido en modo solo lectura, garantizando la mínima alteración del sistema bajo análisis.

Se capturaron más de **25 artefactos forenses** cubriendo memoria volátil (RAM mediante DumpIt), sistema de archivos (MFT, Prefetch, logs .evtx), registro de Windows (hives SYSTEM, SOFTWARE, SAM, SECURITY, DEFAULT), configuración de red, procesos activos, persistencia (Autoruns), historial de navegadores y comandos, entre otros. Cada evidencia fue preservada con su correspondiente hash SHA256 para garantizar la integridad de la cadena de custodia.

El análisis combina herramientas nativas de Windows (PowerShell, `reg.exe`, `wevtutil.exe`, `robocopy.exe`) con utilidades especializadas del ecosistema forense: Sysinternals, NirSoft, Zimmerman Tools y Comae Toolkit. Este enfoque proporciona una visión integral del estado del sistema en el momento de la intervención.

---

## Objetivos

- Adquirir y preservar la **memoria volátil (RAM)** como elemento más sensible dentro de la Order of Volatility.
- Capturar el **estado completo del sistema en ejecución**: procesos, conexiones de red, servicios, tareas programadas y usuarios activos.
- Extraer **artefactos de persistencia** (Autoruns, run keys, scheduled tasks) para identificar posibles mecanismos de autoarranque.
- Recolectar **evidencia del sistema de archivos**: MFT, Prefetch, archivos temporales y rastros de actividad reciente.
- Preservar los **logs de eventos** de Windows (`.evtx`) y el **registro del sistema** para análisis posterior.
- Documentar la **línea base de configuración**: versión de SO, parches instalados, variables de entorno, BitLocker y carpetas compartidas.
- Garantizar la **cadena de custodia** mediante hash de cada evidencia recolectada.

---

## Evidencias Adquiridas

| Artefacto | Origen / Herramienta | Estado |
|---|---|---|
| Memoria RAM | DumpIt (Comae Toolkit) — `memdump.dmp` | ✅ Capturado (SHA256) |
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

## Hallazgos Clave

| Dato | Valor |
|---|---|
| Sistema operativo | Windows 11 Enterprise, build 26100 |
| Herramienta principal | Script Batch `recoleccion2.2.bat` |
| Total de evidencias recolectadas | 25+ artefactos forenses |
| Enfoque de adquisición | Live Response desde USB protegido (solo lectura) |
| Principio aplicado | Order of Volatility (RFC 3227) |

### Implicaciones

- La captura de **memoria RAM** permite el análisis de procesos volátiles, conexiones de red activas, y posibles rootkits o malware en ejecución que no persisten en disco.
- Los **hives del registro** conservan información crítica de configuración del sistema, cuentas de usuario (SAM), y puntos de persistencia (SOFTWARE y SYSTEM).
- La **MFT y el Prefetch** ofrecen una línea de tiempo detallada de la actividad del sistema, incluyendo ejecución de programas y acceso a archivos.
- Los **logs de eventos (.evtx)** registran operaciones de seguridad, instalaciones de software, errores del sistema e inicios de sesión que pueden revelar actividad anómala.

---

## Herramientas Utilizadas

| Herramienta | Versión | Propósito |
|---|---|---|
| **DumpIt (Comae Toolkit)** | x64 | Captura de memoria RAM |
| **psinfo.exe** | Sysinternals | Estadísticas del kernel |
| **LastActivityView.exe** | NirSoft | Rastros de actividad reciente |
| **ExecutedProgramsList.exe** | NirSoft | Programas ejecutados |
| **MFTECmd.exe** | Zimmerman Tools | Extracción de la MFT |
| **autorunsc64.exe** | Sysinternals | Puntos de persistencia |
| **robocopy.exe** | Nativo Windows | Copia forense de artefactos |
| **reg.exe** | Nativo Windows | Exportación de hives del registro |
| **wevtutil.exe** | Nativo Windows | Consulta de logs de eventos |
| **manage-bde.exe** | Nativo Windows | Estado de BitLocker |
| **PowerShell** | Nativo Windows | Cmdlets de sistema y CIM |

---

## Estructura del Repositorio

```
windows11-forensic-case-study/
├── README.md                     # Este archivo — visión general del caso
├── report.md                     # Informe técnico completo del análisis
├── metodologia.md                # Detalle de la metodología forense aplicada
├── hallazgos_clave.md            # Hallazgos clave y resumen ejecutivo
├── teoria/
│   ├── teoria_windows.md         # Fundamentos del sistema Windows
│   ├── teoria_registros_windows.md  # El registro de Windows como evidencia
│   └── teoria_evidencias_windows.md # Tipos de evidencia digital en Windows
├── evidencias/
│   ├── ram/                      # Volcado de memoria RAM
│   ├── procesos/                 # Listado de procesos activos
│   ├── registro/                 # Hives del registro exportados
│   ├── red/                      # Configuración y tráfico de red
│   ├── sistema_archivos/         # MFT, Prefetch, logs
│   ├── persistencia/             # Autoruns y tareas programadas
│   ├── navegadores/              # Historial de Chrome/Edge
│   └── otros/                    # Variables de entorno, HOSTS, clipboard
└── scripts/
    ├── recoleccion2.2.bat        # Script principal de recolección
    ├── recoleccion_KAPE.bat      # Recolección con KAPE
    ├── FTK.bat                   # Lanzador de FTK Imager
    └── LANZAR_MRC.bat            # Script de lanzamiento rápido
```

---

## Metodología

El proceso de adquisición y análisis sigue los principios establecidos en la **Guía de Metodología Forense** detallada en [`metodologia.md`](metodologia.md). Los puntos clave incluyen:

1. **Preparación del entorno**: USB booteable con herramientas forenses configurado en modo solo lectura.
2. **Order of Volatility (RFC 3227)**: Adquisición secuencial desde la evidencia más volátil (RAM) a la menos volátil (disco).
3. **Automatización**: Script batch `recoleccion2.2.bat` que ejecuta y ordena la captura de todos los artefactos.
4. **Preservación**: Generación de hashes SHA256 para cada evidencia, garantizando la integridad y cadena de custodia.
5. **Documentación**: Registro detallado de cada paso, herramienta utilizada y resultado obtenido.

---

## Uso

1. Clona el repositorio: `git clone https://github.com/[redacted]/windows11-forensic-case-study.git`
2. Revisa la metodología en [`metodologia.md`](metodologia.md) para entender el flujo de trabajo.
3. Explora los scripts de recolección en el directorio `scripts/`.
4. Consulta los documentos teóricos en `teoria/` para comprender los fundamentos de cada artefacto.
5. Los archivos de evidencia (sin incluir datos sensibles) se encuentran documentados en `evidencias/`.

> **Nota**: Este repositorio tiene fines educativos y de investigación. No incluye datos personales reales ni información sensible. Todas las IPs, nombres de usuario y datos identificativos han sido [REDACTED] o sustituidos por valores ficticios.

---

## Licencia

Este proyecto se distribuye bajo licencia **MIT**. Consulte el archivo `LICENSE` para más detalles.
