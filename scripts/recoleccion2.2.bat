@echo off
chcp 65001 >nul
:: =========================================================================
:: SCRIPT DE RECOLECCIÓN FORENSE EN VIVO - WINDOWS 11
:: Actividad 15-17: Automatización de Análisis Forense
:: Versión Final con System32 USB + Fallbacks + MACE/ADS Interactivos
:: Ejecutar SIEMPRE como Administrador
:: =========================================================================

:: =========================================================================
:: DETECTAR UNIDAD AUTOMÁTICAMENTE
:: =========================================================================
:: %~dp0 = Unidad y carpeta donde está este script
set SCRIPT_DIR=%~dp0
for %%I in ("%~dp0..") do set TOOLS=%%~fI

:: Ahora las rutas se construyen solas
set SYSINT=%TOOLS%\Sysinternals
set NIRSOFT=%TOOLS%\NirSoft
set IMAGING=%TOOLS%\Imaging
set ZIMMERMAN=%TOOLS%\Zimmerman
set SCRIPTS=%TOOLS%\Scripts
set LOGS=%TOOLS%\Logs

:: =========================================================================
:: CONFIGURACIÓN SYSTEM32 USB (CON FALLBACK)
:: =========================================================================
:: Detectar System32 en el USB (H:\USB_FORENSE\System32)
set "SYSTEM32_USB=%TOOLS%\..\System32"

:: Verificar que existe y configurar variable WINSYS
if exist "%SYSTEM32_USB%\cmd.exe" (
    set "WINSYS=%SYSTEM32_USB%"
    echo [+] System32 USB detectado: %WINSYS%
) else (
    echo [!] ADVERTENCIA: No se encuentra cmd.exe en %SYSTEM32_USB%
    echo [+] Usando System32 del sistema como fallback: %SystemRoot%\System32
    set "WINSYS=%SystemRoot%\System32"
)

echo [+] Script ubicado en: %SCRIPT_DIR%
echo [+] Tools ubicado en: %TOOLS%
echo [+] WINSYS activo: %WINSYS%
echo.


:: --- PEDIR LETRA DE UNIDAD DE EVIDENCIA AL USUARIO ---
echo [+] ============================================================
echo [+] SCRIPT DE RECOLECCIÓN FORENSE - WINDOWS 11
echo [+] ============================================================
set /p EVIDENCE_LETTER=Introduce la letra de la unidad donde guardar la evidencia (ej: F): 
set EVIDENCE=%EVIDENCE_LETTER%:\Evidence

:: Verificar que la unidad existe
if not exist "%EVIDENCE_LETTER%:\" (
    echo [ERROR] La unidad %EVIDENCE_LETTER%: no existe. Verifica la letra.
    pause
    exit /b 1
)

:: Crear carpeta única con fecha y hora
set DATE=%date:~-4,4%%date:~-7,2%%date:~-10,2%_%time:~0,2%%time:~3,2%
set EVIDENCE_DIR=%EVIDENCE%\%DATE%

:: Crear estructura de directorios en la evidencia
mkdir "%EVIDENCE_DIR%"
mkdir "%EVIDENCE_DIR%\RAM"
mkdir "%EVIDENCE_DIR%\Artifacts\Navegadores"
mkdir "%EVIDENCE_DIR%\Processes"
mkdir "%EVIDENCE_DIR%\Network"
mkdir "%EVIDENCE_DIR%\Registry"
mkdir "%EVIDENCE_DIR%\SystemInfo"
mkdir "%EVIDENCE_DIR%\Artifacts"
mkdir "%EVIDENCE_DIR%\Logs"

echo [+] ============================================================
echo [+] INICIANDO RECOLECCIÓN FORENSE AUTOMATIZADA
echo [+] Fecha: %DATE%
echo [+] Destino: %EVIDENCE_DIR%
echo [+] ============================================================

:: =========================================================================
:: RECOLECIÓN DE EVIDENCIAS
:: =========================================================================

:: --- 3. MEMORIA RAM (CON DUMPIT x64 - MÉTODO DEFINITIVO) ---
echo [+] 3. Capturando Memoria RAM (Modo Silencioso)...

if exist "%IMAGING%\Comae-Toolkit\x64\DumpIt.exe" (
    echo [+] Iniciando DumpIt x64... Por favor, espera, esto puede tardar unos minutos.
    echo [+] [INFO] El volcado ira directo a la evidencia. No toques nada.
    
    :: 1. Copiamos la herramienta a F: para evadir el bloqueo de drivers de VirtualBox
    copy /Y "%IMAGING%\Comae-Toolkit\x64\DumpIt.exe" "%EVIDENCE_DIR%\RAM\DumpIt_Ejecutable.exe" >nul
    
    :: 2. Ejecutamos DumpIt desde F: y forzamos la ruta de salida con parámetros ocultos
    :: start /wait hace que el script espere a que termine la RAM antes de continuar.
    start /wait "" "%EVIDENCE_DIR%\RAM\DumpIt_Ejecutable.exe" /quiet /output "%EVIDENCE_DIR%\RAM\memdump.dmp"
    
    :: 3. Borramos la herramienta copiada para dejar la evidencia limpia
    del /f /q "%EVIDENCE_DIR%\RAM\DumpIt_Ejecutable.exe" 2>nul
    
    :: 4. Verificamos el resultado
    if exist "%EVIDENCE_DIR%\RAM\memdump.dmp" (
        echo [+] RAM: Captura completada exitosamente sin tocar el disco C:.
        dir "%EVIDENCE_DIR%\RAM\memdump.dmp" /b
        
        echo [+] Generando hash SHA-256 de la RAM...
        certutil -hashfile "%EVIDENCE_DIR%\RAM\memdump.dmp" SHA256 > "%EVIDENCE_DIR%\RAM\hashes.txt"
    ) else (
        echo [!] RAM: Falló la captura. Revisa las alertas de Windows Defender.
    )

) else (
    echo [!] ERROR CRITICO: DumpIt x64 no disponible.
)

:: --- 4. PROCESOS EN EJECUCIÓN ---
echo [+] 4. Listando Procesos en Ejecución...
chcp 65001 >nul
"%WINSYS%\tasklist.exe" /V > "%EVIDENCE_DIR%\Processes\procesos.txt"

:: --- 5. ESTADÍSTICAS DEL KERNEL ---
echo [+] 5. Recopilando Estadísticas del Kernel...
chcp 65001 >nul
"%SYSINT%\psinfo.exe" /accepteula > "%EVIDENCE_DIR%\SystemInfo\kernel_info.txt" 2>nul

:: --- 6. ARCHIVOS TEMPORALES ---
echo [+] 6. Listando Archivos Temporales...
chcp 65001 >nul
"%WINSYS%\cmd.exe" /c dir C:\Windows\Temp /S > "%EVIDENCE_DIR%\Artifacts\archivos_temp.txt"
"%WINSYS%\cmd.exe" /c dir %TEMP% /S >> "%EVIDENCE_DIR%\Artifacts\archivos_temp.txt" 2>nul

:: --- 7. RASTROS EN EL SISTEMA DE FICHEROS ---
echo [+] 7. Exportando Rastros del Sistema de Ficheros...
mkdir "%EVIDENCE_DIR%\Artifacts" 2>nul

if exist "%NIRSOFT%\LastActivityView.exe" (
    echo [+] Ejecutando LastActivityView...
    start /wait "" "%NIRSOFT%\LastActivityView.exe" /shtml "%EVIDENCE_DIR%\Artifacts\actividad_reciente.html"
    timeout /t 5 /nobreak >nul
    if exist "%EVIDENCE_DIR%\Artifacts\actividad_reciente.html" (
        echo [+] LastActivityView: HTML generado correctamente
    ) else (
        echo [!] LastActivityView: No se generó el HTML
    )
) else (
    echo [!] LastActivityView: Herramienta no encontrada
)

:: --- 8. CONFIGURACIÓN FÍSICA ---
echo [+] 8. Recopilando Configuración Física...
"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass ^
  -Command ^
    "Get-CimInstance Win32_ComputerSystem | Out-File '%EVIDENCE_DIR%\SystemInfo\config_fisica.txt' -Encoding UTF8; " ^
    "Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors | Out-File '%EVIDENCE_DIR%\SystemInfo\config_fisica.txt' -Append -Encoding UTF8; " ^
    "Get-CimInstance Win32_PhysicalMemory | Select-Object Capacity,Manufacturer,PartNumber | Out-File '%EVIDENCE_DIR%\SystemInfo\config_fisica.txt' -Append -Encoding UTF8; " ^
    "Get-Disk | Select-Object Number,FriendlyName,Size,BusType,PartitionStyle | Out-File '%EVIDENCE_DIR%\SystemInfo\config_fisica.txt' -Append -Encoding UTF8; " ^
    "Get-NetAdapter | Select-Object Name,InterfaceDescription,Status,MacAddress,LinkSpeed | Out-File '%EVIDENCE_DIR%\SystemInfo\config_fisica.txt' -Append -Encoding UTF8"


:: --- 9. TOPOLOGÍA DE RED ---
echo [+] 9. Capturando Topología de Red...

:: Forzamos temporalmente la codificación UTF-8 en la consola
chcp 65001 >nul

"%WINSYS%\ipconfig.exe" /all > "%EVIDENCE_DIR%\Network\topologia_red.txt"
"%WINSYS%\route.exe" print >> "%EVIDENCE_DIR%\Network\topologia_red.txt"
"%WINSYS%\arp.exe" -a >> "%EVIDENCE_DIR%\Network\topologia_red.txt"

:: --- 10. TRÁFICO DE RED ---
echo [+] 10. Capturando Conexiones de Red Activas...
"%WINSYS%\netstat.exe" -ano > "%EVIDENCE_DIR%\Network\trafico_red.txt"

:: --- 11. CONTENIDOS DE DISCOS ---
echo [+] 11. Listando Contenido de Discos...
"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -Command "Get-Volume | Select-Object DriveLetter,FileSystemLabel,SizeRemaining,Size | Out-File '%EVIDENCE_DIR%\SystemInfo\discos.txt'"

:: --- 12. REGISTRO DE WINDOWS ---
echo [+] 12. Exportando Hives del Registro...
mkdir "%EVIDENCE_DIR%\Registry\Hives" 2>nul
mkdir "%EVIDENCE_DIR%\Registry\Export" 2>nul

:: HKLM - Hives físicos (reg save - requiere admin)
echo [+] Exportando HKLM (Hives físicos)...
"%WINSYS%\reg.exe" save HKLM\SYSTEM "%EVIDENCE_DIR%\Registry\Hives\SYSTEM" 2>nul
"%WINSYS%\reg.exe" save HKLM\SOFTWARE "%EVIDENCE_DIR%\Registry\Hives\SOFTWARE" 2>nul
"%WINSYS%\reg.exe" save HKLM\SAM "%EVIDENCE_DIR%\Registry\Hives\SAM" 2>nul
"%WINSYS%\reg.exe" save HKLM\SECURITY "%EVIDENCE_DIR%\Registry\Hives\SECURITY" 2>nul
"%WINSYS%\reg.exe" save HKLM\DEFAULT "%EVIDENCE_DIR%\Registry\Hives\DEFAULT" 2>nul

:: HKCU - Usuario actual (reg export)
echo [+] Exportando HKCU (Usuario actual)...
"%WINSYS%\reg.exe" export HKCU "%EVIDENCE_DIR%\Registry\Export\HKCU_CurrentUser.reg" 2>nul

:: HKU - Todos los usuarios cargados
echo [+] Exportando HKU (Usuarios cargados)...
"%WINSYS%\reg.exe" export HKU "%EVIDENCE_DIR%\Registry\Export\HKU_AllUsers.reg" 2>nul

:: HKCR - Clases de archivo (combinado)
echo [+] Exportando HKCR (Clases de archivo)...
"%WINSYS%\reg.exe" export HKCR "%EVIDENCE_DIR%\Registry\Export\HKCR_FileClasses.reg" 2>nul

:: HKCC - Configuración de hardware actual
echo [+] Exportando HKCC (Hardware actual)...
"%WINSYS%\reg.exe" export HKCC "%EVIDENCE_DIR%\Registry\Export\HKCC_Hardware.reg" 2>nul

:: --- 13. HISTORIAL DE COMANDOS ---
echo [+] 13. Exportando Historial de Comandos...
type %APPDATA%\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt > "%EVIDENCE_DIR%\Artifacts\powershell_history.txt" 2>nul

:: --- 14. SERVICIOS ---
echo [+] 14. Exportando Servicios...
chcp 65001 >nul
"%WINSYS%\sc.exe" query > "%EVIDENCE_DIR%\SystemInfo\servicios.txt"

:: --- 15. TAREAS PROGRAMADAS ---
echo [+] 15. Exportando Tareas Programadas...
chcp 65001 >nul
"%WINSYS%\schtasks.exe" /query /fo LIST > "%EVIDENCE_DIR%\SystemInfo\tareas_programadas.txt"


:: --- 16. PROGRAMAS EJECUTADOS ---
echo [+] 16. Listando Programas Ejecutados...
mkdir "%EVIDENCE_DIR%\Artifacts" 2>nul

if exist "%NIRSOFT%\ExecutedProgramsList.exe" (
    echo [+] Ejecutando ExecutedProgramsList...
    start /wait "" "%NIRSOFT%\ExecutedProgramsList.exe" /shtml "%EVIDENCE_DIR%\Artifacts\programas_ejecutados.html"
    timeout /t 5 /nobreak >nul
    if exist "%EVIDENCE_DIR%\Artifacts\programas_ejecutados.html" (
        echo [+] ExecutedProgramsList: HTML generado correctamente
    ) else (
        echo [!] ExecutedProgramsList: No se generó el HTML
    )
) else (
    echo [!] ExecutedProgramsList: Herramienta no encontrada
)

:: --- 16.2. PROGRAMAS INSTALADOS ---
echo [+] 16.2. Exportando Programas Instalados...

"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" ^
  -NoProfile -ExecutionPolicy Bypass ^
  -Command "Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* | Select-Object DisplayName,DisplayVersion,Publisher,InstallDate | Sort-Object DisplayName" ^
  > "%EVIDENCE_DIR%\Artifacts\programas_instalados.txt"

if exist "%EVIDENCE_DIR%\Artifacts\programas_instalados.txt" (
    echo [+] Programas instalados exportados correctamente
) else (
    echo [!] No se pudo generar el listado de programas instalados
)

:: --- 17. MBR y GPT (PowerShell - Más estable) ---
echo [+] 17-18. Guardando Información MBR y GPT...
"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -Command "Get-Disk | Select-Object Number, FriendlyName, Size, PartitionStyle | Out-File -FilePath '%EVIDENCE_DIR%\SystemInfo\particiones.txt' -Encoding UTF8"
"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -Command "Get-Partition | Select-Object DiskNumber, PartitionNumber, Type, Size, DriveLetter | Out-File -FilePath '%EVIDENCE_DIR%\SystemInfo\particiones.txt' -Append -Encoding UTF8"

:: --- 19. MFT ---
echo [+] 19. Extrayendo MFT ($MFT)...
if exist "%ZIMMERMAN%\MFTECmd.exe" (
    "%ZIMMERMAN%\MFTECmd.exe" -f C:\$MFT --csv "%EVIDENCE_DIR%\Artifacts\MFT_Export"
) else (
    copy /Y "C:\$MFT" "%EVIDENCE_DIR%\Artifacts\MFT" 2>nul
)

:: --- 22. PREFETCH ---
echo [+] 22. Copiando archivos Prefetch...

"%WINSYS%\robocopy.exe" "C:\Windows\Prefetch" "%EVIDENCE_DIR%\Artifacts\Prefetch" /E /COPY:DAT /R:1 /W:1 >nul

if exist "%EVIDENCE_DIR%\Artifacts\Prefetch" (
    echo [+] Prefetch copiados correctamente
) else (
    echo [!] No se pudieron copiar los Prefetch
)

:: --- 23. LOGS ---
echo [+] 23. Copiando Logs de Eventos...

"%WINSYS%\robocopy.exe" "C:\Windows\System32\winevt\Logs" "%EVIDENCE_DIR%\Logs\Eventos" /E /COPY:DAT /R:1 /W:1 >nul

if exist "%EVIDENCE_DIR%\Logs\Eventos" (
    echo [+] Logs copiados correctamente
) else (
    echo [!] No se pudieron copiar los Logs de Eventos
)

:: --- 24. LISTADO DE PARCHES ---
echo [+] 24. Exportando Parches Instalados...

"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" ^
  -NoProfile -ExecutionPolicy Bypass ^
  -Command "Get-HotFix | Select-Object HotFixID,Description,InstalledOn | Out-File -FilePath '%EVIDENCE_DIR%\SystemInfo\parches.txt' -Encoding UTF8"

if exist "%EVIDENCE_DIR%\SystemInfo\parches.txt" (
    echo [+] Parches exportados correctamente
) else (
    echo [!] No se pudo generar el listado de parches
)


:: --- 25. VERSIÓN DE WINDOWS ---
echo [+] 25. Exportando Versión de Windows...
"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass ^
  -Command ^
    "'OS Caption: ' + (Get-CimInstance Win32_OperatingSystem).Caption | Out-File -FilePath '%EVIDENCE_DIR%\SystemInfo\versionWindows_detalle.txt' -Encoding UTF8; " ^
    "'DisplayVersion: ' + (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion | Out-File -FilePath '%EVIDENCE_DIR%\SystemInfo\versionWindows_detalle.txt' -Append -Encoding UTF8; " ^
    "'Build: ' + (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuild | Out-File -FilePath '%EVIDENCE_DIR%\SystemInfo\versionWindows_detalle.txt' -Append -Encoding UTF8"

if exist "%EVIDENCE_DIR%\SystemInfo\versionWindows.txt" (
    echo [+] Version detallada exportada correctamente
) else (
    echo [!] No se pudo generar la versión detallada de Windows
)

:: --- PERSISTENCIAS Y AUTOARRANQUE ---
echo [+] [EXTRA] Recopilando Puntos de Persistencia (Autoruns)...

if exist "%SYSINT%\autorunsc64.exe" (
    echo [+] Ejecutando Autoruns de Sysinternals...
    "%SYSINT%\autorunsc64.exe" -a * -c -h -accepteula > "%EVIDENCE_DIR%\SystemInfo\persistencias_autoruns.csv" 2>nul
    
    if exist "%EVIDENCE_DIR%\SystemInfo\persistencias_autoruns.csv" (
        echo [+] Puntos de persistencia exportados correctamente
    ) else (
        echo [!] No se pudo generar el reporte de Autoruns
    )
) else (
    echo [!] Herramienta autorunsc64.exe no encontrada en el USB.
)
:: --- 26. CARPETAS COMPARTIDAS ---
echo [+] 26. Exportando Carpetas Compartidas...
chcp 65001 >nul
"%WINSYS%\net.exe" share > "%EVIDENCE_DIR%\Network\carpetas_compartidas.txt" 2>nul

:: --- 27. VOLÚMENES CIFRADOS (BITLOCKER) ---
echo [+] 27. Comprobando estado de Volúmenes Cifrados...
"%WINSYS%\manage-bde.exe" -status > "%EVIDENCE_DIR%\SystemInfo\bitlocker_status.txt" 2>nul

:: --- 28. PORTAPAPELES ---
echo [+] 28. Extrayendo contenido del Portapapeles...
"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -Command "Get-Clipboard -ErrorAction SilentlyContinue | Out-File -FilePath '%EVIDENCE_DIR%\Artifacts\portapapeles.txt' -Encoding UTF8" 2>nul

:: --- 29. ÚLTIMAS BÚSQUEDAS Y RECIENTES ---
echo [+] 29. Copiando Archivos Recientes y Busquedas del Explorador...
mkdir "%EVIDENCE_DIR%\Artifacts\Recientes" 2>nul
"%WINSYS%\robocopy.exe" "%APPDATA%\Microsoft\Windows\Recent" "%EVIDENCE_DIR%\Artifacts\Recientes" /E /COPY:DAT /R:1 /W:1 >nul
"%WINSYS%\reg.exe" export "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\WordWheelQuery" "%EVIDENCE_DIR%\Registry\Export\Busquedas_Explorador.reg" 2>nul

@REM :: --- 30. GRABACIONES PENDIENTES ---
@REM echo [+] 30. Comprobando Grabaciones Pendientes (CD/DVD)...
@REM "%WINSYS%\cmd.exe" /c dir "%LOCALAPPDATA%\Microsoft\Windows\Burn\Burn" /S > "%EVIDENCE_DIR%\Artifacts\grabaciones_pendientes.txt" 2>nul

:: --- 30. HISTORIAL Y COOKIES (NAVEGADORES) ---
echo [+] 30. Copiando bases de datos de Navegadores (Chrome/Edge)...
:: Extracción nativa de Google Chrome
"%WINSYS%\cmd.exe" /c copy /Y "%LOCALAPPDATA%\Google\Chrome\User Data\Default\History" "%EVIDENCE_DIR%\Artifacts\Navegadores\Chrome_History" 2>nul
"%WINSYS%\cmd.exe" /c copy /Y "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Network\Cookies" "%EVIDENCE_DIR%\Artifacts\Navegadores\Chrome_Cookies" 2>nul
:: Extracción nativa de Microsoft Edge
"%WINSYS%\cmd.exe" /c copy /Y "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\History" "%EVIDENCE_DIR%\Artifacts\Navegadores\Edge_History" 2>nul
"%WINSYS%\cmd.exe" /c copy /Y "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Network\Cookies" "%EVIDENCE_DIR%\Artifacts\Navegadores\Edge_Cookies" 2>nul

:: --- 31. FICHEROS IMPRESOS ---
echo [+] 31. Capturando historial de impresión...
"%WINSYS%\wevtutil.exe" qe Microsoft-Windows-PrintService/Operational /f:text > "%EVIDENCE_DIR%\Artifacts\ficheros_impresos.txt" 2>nul


:: --- 32. VARIABLES DE ENTORNO ---
echo [+] 32. Exportando variables de entorno...
chcp 65001 >nul
"%WINSYS%\cmd.exe" /c set > "%EVIDENCE_DIR%\SystemInfo\variables_entorno.txt"

:: --- 33. PST / OST ---
echo [+] 33. Buscando archivos PST y OST...
chcp 65001 >nul
"%WINSYS%\cmd.exe" /c dir /s /b C:\Users\*.pst C:\Users\*.ost > "%EVIDENCE_DIR%\Artifacts\pst_ost.txt" 2>nul

:: --- 34. PAPELERA DE RECICLAJE ---
echo [+] 34. Listando contenido de la papelera...
chcp 65001 >nul
"%WINSYS%\cmd.exe" /c dir /s /b C:\$Recycle.Bin > "%EVIDENCE_DIR%\Artifacts\papelera.txt" 2>nul

:: --- 35. FICHERO HOSTS ---
echo [+] 35. Copiando archivo HOSTS...
chcp 65001 >nul
"%SystemRoot%\System32\cmd.exe" /c copy "%SystemRoot%\System32\drivers\etc\hosts" "%EVIDENCE_DIR%\Network\hosts.txt" >nul 2>&1

:: --- 36. EJECUTABLES NO FIRMADOS PARA PERFILES DE USUARIOS---
echo [+] 36. Buscando ejecutables no firmados en perfiles de usuario...
"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass ^
"Get-ChildItem -Recurse C:\Users -Filter *.exe -ErrorAction SilentlyContinue | Get-AuthenticodeSignature | Where-Object { $_.Status -ne 'Valid' } | Out-File '%EVIDENCE_DIR%\Artifacts\unsigned_executables.txt' -Encoding UTF8"

:: --- ÍTEM EXTRA: MAPEO DE CONEXIONES POR PROCESO (TCPVCON) ---
echo [+] [EXTRA] Exportando conexiones de red en formato CSV...

if exist "%SYSINT%\tcpvcon64.exe" (
    :: IMPORTANTE: -n evita que genere tráfico DNS. -c exporta a CSV. -a muestra todas las conexiones.
    "%SYSINT%\tcpvcon64.exe" -a -n -c -accepteula > "%EVIDENCE_DIR%\Network\conexiones_procesos.csv" 2>nul
)
:: =========================================================================
:: 3. INTEGRIDAD Y CIERRE
:: =========================================================================

:: --- COPIA ADICIONAL---
echo [+] Copia forense adicional con RawCopy64...
if exist "%ZIMMERMAN%\RawCopy64.exe" (
    "%ZIMMERMAN%\RawCopy64.exe" /source:C:\$MFT /dest:"%EVIDENCE_DIR%\Artifacts\MFT_RawCopy" /hash:MD5 > "%EVIDENCE_DIR%\Artifacts\MFT_RawCopy_hash.txt"

)

:: --- GENERACIÓN DE HASHES DE LA EVIDENCIA (MANIFIESTO COMPLETO) ---
echo [+] Generando Manifiesto Criptografico de todas las evidencias...

"%WINSYS%\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass ^
  -Command "Get-ChildItem -Path '%EVIDENCE_DIR%' -Recurse -File | Where-Object { $_.Name -ne 'Manifiesto_Hashes.txt' } | Get-FileHash -Algorithm MD5 | Select-Object Hash, Path | Out-File -FilePath '%EVIDENCE_DIR%\Manifiesto_Hashes.txt' -Encoding UTF8"

if exist "%EVIDENCE_DIR%\Manifiesto_Hashes.txt" (
    echo [+] Manifiesto MD5 generado correctamente con todos los archivos.
) else (
    echo [!] Error al generar los hashes.
)

:: --- RESUMEN FINAL ---
echo [+] ============================================================
echo [+] RECOLECCIÓN FINALIZADA CORRECTAMENTE
echo [+] Evidence stored in: %EVIDENCE_DIR%
echo [+] ============================================================
"%WINSYS%\cmd.exe" /c dir /b "%EVIDENCE_DIR%" /S > "%EVIDENCE_DIR%\filelist.txt"
echo [+] Lista de archivos: %EVIDENCE_DIR%\filelist.txt
echo.
echo [+] Presiona cualquier tecla para salir...
pause