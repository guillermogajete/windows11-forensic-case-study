## Teoría y Metodología: Estructura Forense de Windows

Este documento detalla la estructura lógica del sistema operativo Windows desde la perspectiva del análisis forense en vivo.

* **Ruta:** `C:\Windows\`

## 1. Estructura del Sistema de Archivos

| Directorio | Descripción | Relevancia Forense |
|---|---|---|
| `C:\Windows\System32\` | Binarios del sistema, bibliotecas DLL | Crítica |
| `C:\Windows\Prefetch\` | Archivos .pf con trazas de ejecución | Crítica |
| `C:\Windows\Temp\` | Archivos temporales del sistema | Importante |
| `C:\Windows\System32\winevt\Logs\` | Logs de eventos (.evtx) | Crítica |
| `C:\Windows\System32\drivers\etc\hosts` | Resoluciones DNS estáticas | Útil |

## 2. Principios Forenses Aplicados

**Order of Volatility (RFC 3227):** Establece que la evidencia digital debe recolectarse comenzando por los datos más volátiles (registros en memoria RAM) y avanzando hacia los más persistentes (discos duros). En un live response sobre Windows 11, el orden típico es: 1) memoria volátil (RAM), 2) estado de la red, 3) procesos en ejecución, 4) archivos del sistema, 5) registro de Windows, 6) discos.

**Principio de Intercambio de Locard:** Todo contacto entre un sujeto y un sistema Windows deja trazas. La ejecución de un programa genera entradas en Prefetch, el registro de eventos y posiblemente en Jump Lists o el registro `UserAssist`.

**Live Response vs Post-mortem:** El análisis en vivo (live response) recolecta datos del sistema en funcionamiento, capturando información volátil que se pierde al apagar el equipo. El análisis post-mortem trabaja sobre imágenes forenses del disco, permitiendo un examen más profundo pero perdiendo el estado de la RAM y conexiones de red activas.

## 3. Artefactos Clave en Windows Forense

| Artefacto | Ruta | Propósito Forense |
|---|---|---|
| $MFT | `C:\$MFT` | Tabla maestra de archivos NTFS |
| Prefetch | `C:\Windows\Prefetch\*.pf` | Trazas de ejecución de programas |
| Event Logs | `C:\Windows\System32\winevt\Logs\*.evtx` | Registro de eventos del sistema |
| Registry Hives | `C:\Windows\System32\config\` | Configuración del sistema y usuarios |
| Recycle Bin | `C:\$Recycle.Bin` | Archivos eliminados |
| Recent Files | `%APPDATA%\Microsoft\Windows\Recent` | Accesos directos a documentos recientes |

## 4. Declaración para Informe Pericial

> "Se ha realizado un análisis forense en vivo sobre un sistema Windows 11 siguiendo el principio de Order of Volatility (RFC 3227). Se recolectaron artefactos críticos como la $MFT, archivos Prefetch, registros de eventos (Event Logs .evtx), y las colmenas del registro del sistema. El examen sigue la metodología de live response para preservar la evidencia volátil antes de cualquier alteración del sistema, garantizando la integridad y cadena de custodia de los datos obtenidos."
