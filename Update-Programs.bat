
:: Header:
:: dev: Herzz09
:: date: 29/11/2026
:: name: Update-Programs.bat

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 1. Initials commands
@echo off
chcp 65001>nul
title Update Programs
cls
echo.

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 2. Create Data and Log
set "Phase=%~1"
set "IsAdmin=0"
net session >nul 2>&1
if %errorlevel% == 0 set "IsAdmin=1"
set "DataDir=%~dp0Data"
set "ScriptsDir=%~dp0Scripts"
if not exist "%DataDir%" mkdir "%DataDir%" >nul
if not exist "%ScriptsDir%" mkdir "%ScriptsDir%" >nul
set "RunStart=%~2"
set "StartIso=%~3"
if not "%Phase%"=="ADMIN" for /f "usebackq tokens=1,2" %%A in (`powershell -NoProfile -Command "$d = Get-Date; $d.ToString('s') + ' ' + $d.ToString('yyyy-MM-dd_HH-mm-ss')"`) do (
    set "StartIso=%%A"
    set "RunStart=%%B"
)
set "LogFile=%DataDir%\update_log.dat"
set "WgDir=%LOCALAPPDATA%\Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState\DiagOutputDir"
set "ErrCount=0"
if "%Phase%"=="ADMIN" set "ErrCount=%~5"
set "ReportName=report.txt"
set "ReportFile=%~dp0%ReportName%"
set "QueueFile=%TEMP%\upd_admin_%RunStart%.txt"
set "StopFile=%TEMP%\upd_stop_%RunStart%%Phase%.txt"
set "UPD_STUCK=%TEMP%\upd_stuck_%RunStart%.txt"
set "StepView=1"

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 3. Select the linguage
if "%Phase%"=="ADMIN" goto Admin_Lang
echo Select your prefered language
echo.

echo ========================
echo ===== 1) English   =====
echo ========================
echo ===== 2) Spanish   =====
echo ========================
echo ===== 3) Portugues =====
echo ========================

echo.
choice /c "123" /n /m "Select the option: "
goto %errorlevel%

:Admin_Lang
if "%~4"=="EN" goto 1
if "%~4"=="SP" goto 2
goto 3

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 3.1. English
:1
cls
echo.
echo Updating the programs and apps in the store...

set "LANG_ID=EN"
set "DateFmt=yyyy-dd-MM HH:mm:ss"
set "M_TITLE=Update Programs"
set "M_START=SCRIPT STARTED"
set "M_LANG=Language selected: English"
set "M_WINGET=Starting winget upgrade"
set "M_WINDOWS=Starting Windows Update and drivers"
set "M_CHECK=Checking which apps have updates..."
set "M_NOWG=Winget was not found on this PC. Installing..."
set "M_NOAPPS=No app updates available"
set "M_FALLBACK=Could not list the apps one by one. Running winget upgrade --all"
set "M_UPD=Updating"
set "M_APP=Application"
set "M_OK=updated successfully"
set "M_REBOOT=updated, restart required"
set "M_SKIP=no applicable update"
set "M_QUEUED=needs administrator rights, it will be updated at the end"
set "M_ERR_APP=Error in application"
set "M_EXIT=Exit"
set "M_NOFIX=No fix registered in Scripts\update_soluctions.ps1"
set "M_WU_OK=Windows Update and drivers updated successfully"
set "M_ERR_WU=Error in Windows Update and drivers"
set "M_FINISH=SCRIPT FINISHED - errors:"
set "M_RESTART=Restarting the pc"
set "M_TOTAL=total time:"
set "M_REPORT=The final report is in the file"
set "M_PREP_WU=Preparing Windows and driver updates..."
set "M_ERRS=Redirecting errors to the final report..."
set "M_DONE=Update complete! Restarting the machine..."
set "M_ADMIN_LOG=Starting the administrator step"
goto Begin

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 3.2. Spanish
:2
cls
echo.
echo Actualizando los programas y apps en la tienda...

set "LANG_ID=SP"
set "DateFmt=yyyy-MM-dd HH:mm:ss"
set "M_TITLE=Actualizar programas"
set "M_START=SCRIPT INICIADO"
set "M_LANG=Idioma seleccionado: Español"
set "M_WINGET=Iniciando winget upgrade"
set "M_WINDOWS=Iniciando Windows Update y drivers"
set "M_CHECK=Comprobando qué apps tienen actualización..."
set "M_NOWG=No se encontró winget en este equipo. Instalando..."
set "M_NOAPPS=No hay actualizaciones de aplicaciones disponibles"
set "M_FALLBACK=No se pudo listar las apps una por una. Ejecutando winget upgrade --all"
set "M_UPD=Actualizando"
set "M_APP=Aplicación"
set "M_OK=actualizada con éxito"
set "M_REBOOT=actualizada, requiere reinicio"
set "M_SKIP=sin actualización aplicable"
set "M_QUEUED=necesita permisos de administrador, se actualizará al final"
set "M_ERR_APP=Error en la aplicación"
set "M_EXIT=Salida"
set "M_NOFIX=Sin solución registrada en Scripts\update_soluctions.ps1"
set "M_WU_OK=Windows Update y drivers actualizados con éxito"
set "M_ERR_WU=Error en Windows Update y drivers"
set "M_FINISH=SCRIPT FINALIZADO - errores:"
set "M_RESTART=Reiniciando el pc"
set "M_TOTAL=tiempo total:"
set "M_REPORT=El informe final está en el archivo"
set "M_PREP_WU=Preparando actualizaciones de Windows y de drivers..."
set "M_ERRS=Redirigiendo los errores al informe final..."
set "M_DONE=¡Actualización completada! Reiniciando la máquina..."
set "M_ADMIN_LOG=Iniciando el paso de administrador"
goto Begin

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 3.3. Portuguese
:3
cls
echo.
echo Atualizando os programas e apps da loja...

set "LANG_ID=PT"
set "DateFmt=yyyy-MM-dd HH:mm:ss"
set "M_TITLE=Atualizar programas"
set "M_START=SCRIPT INICIADO"
set "M_LANG=Idioma selecionado: Português"
set "M_WINGET=Iniciando winget upgrade"
set "M_WINDOWS=Iniciando Windows Update e drivers"
set "M_CHECK=Verificando quais apps têm atualização..."
set "M_NOWG=O winget não foi encontrado neste PC. Instalando..."
set "M_NOAPPS=Nenhuma atualização de aplicativo disponível"
set "M_FALLBACK=Não foi possível listar os apps um a um. Rodando winget upgrade --all"
set "M_UPD=Atualizando"
set "M_APP=Aplicativo"
set "M_OK=atualizado com sucesso"
set "M_REBOOT=atualizado, requer reinício"
set "M_SKIP=sem atualização aplicável"
set "M_QUEUED=precisa de permissão de administrador, será atualizado no final"
set "M_ERR_APP=Erro em aplicativo"
set "M_EXIT=Saída"
set "M_NOFIX=Sem solução cadastrada em Scripts\update_soluctions.ps1"
set "M_WU_OK=Windows Update e drivers atualizados com sucesso"
set "M_ERR_WU=Erro no Windows Update e drivers"
set "M_FINISH=SCRIPT FINALIZADO - erros:"
set "M_RESTART=Reiniciando o pc"
set "M_TOTAL=tempo total:"
set "M_REPORT=O relatório final está no arquivo"
set "M_PREP_WU=Preparando atualização do Windows e dos drivers..."
set "M_ERRS=Redirecionando os erros para o relatório final..."
set "M_DONE=Atualização concluída! Reiniciando a máquina..."
set "M_ADMIN_LOG=Iniciando o passo de administrador"
goto Begin

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 3.4. For the language chosen
:Begin
title %M_TITLE%
if "%Phase%"=="ADMIN" goto AdminPhase
call :LogStart
call :Log INFO "%M_LANG%"

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4. Start updates

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.1 Run Winget
:Winget
call :WatchStart
call :Log UPDATE "%M_WINGET%"
call :WingetRun
if "%IsAdmin%"=="0" goto AdminLaunch

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.1.1. Updating Windows drivers
:Windows_Drivers
cls
echo.
echo %M_PREP_WU%
call :Log INFO "%M_WINDOWS%"
call :WindowsRun

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.1.2. Status error
:Error
if not "%ErrCount%"=="0" (
    echo.
    echo %M_ERRS%
)
call :Elapsed
call :Log INFO "%M_FINISH% %ErrCount% - %M_TOTAL% %TotalTime%"
call :Report
call :WatchStop

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.1.3. Status restart
:Restart
call :Log INFO "%M_RESTART%"
shutdown -r -t 60

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.2. For all exits
cls
echo.
echo %M_REPORT% %ReportName%
echo.
echo %M_DONE%
goto Cancel_%LANG_ID%

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.2.1 Cancel in English
:Cancel_EN
choice /c Y /n /m "Do you want to cancel the restart [Y]? "
shutdown -a
echo.
echo Restart canceled.
goto Cancel_End

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.2.2 Cancel in Spanish
:Cancel_SP
choice /c S /n /m "¿Quieres cancelar el reinicio [S]? "
shutdown -a
echo.
echo Reinicio cancelado.
goto Cancel_End

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::4.2.3 Cancel in Portuguese
:Cancel_PT
choice /c S /n /m "Deseja cancelar o reinício [S]? "
shutdown -a
echo.
echo Reinício cancelado.
goto Cancel_End

:Cancel_End
timeout /t 3 /nobreak >nul
exit 0

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.3. Administrator step: apps that need administrator rights and Windows Update

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.3.1. Launcher admin
:AdminLaunch
call :WatchStop
if defined UPD_STUCK del "%UPD_STUCK%" >nul 2>&1
echo.
set "SelfBat=%~f0"
powershell -NoProfile -WindowStyle Hidden -Command "try { $q = [char]34; $a = '/c ' + $q + $q + $env:SelfBat + $q + ' ADMIN ' + $env:RunStart + ' ' + $env:StartIso + ' ' + $env:LANG_ID + ' ' + $env:ErrCount + $q; $p = Start-Process cmd.exe -ArgumentList $a -Verb RunAs -Wait -PassThru; exit $p.ExitCode } catch { exit 1223 }"
if %errorlevel% == 1223 goto AdminDeclined
exit 0

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.3.2. Declined admin
:AdminDeclined
call :Stamp AppStart
call :Stamp AppFinish
if exist "%QueueFile%" for /f "usebackq tokens=1,2* delims=|" %%I in ("%QueueFile%") do call :Result "%%K" 1223
if exist "%QueueFile%" del "%QueueFile%" >nul 2>&1
call :ResultWU 1223
goto Error

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 4.3.3 Phase Admin
:AdminPhase
cls
echo.
call :Log UPDATE "%M_ADMIN_LOG%"
call :WatchStart
call :AdminRun
goto Windows_Drivers

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 5. Helpers
:LogStart
powershell -NoProfile -Command "Add-Content -LiteralPath $env:LogFile -Value ([Environment]::NewLine + ([datetime]$env:StartIso).ToString($env:DateFmt) + ' | ' + '[INFO]'.PadRight(8) + ' | ' + $env:M_START) -Encoding UTF8"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6 Log LEVEL "messages"
:Log
set "LOGLVL=%~1"
set "LOGMSG=%~2"
powershell -NoProfile -Command "Add-Content -LiteralPath $env:LogFile -Value ((Get-Date).ToString($env:DateFmt) + ' | ' + ('[' + $env:LOGLVL + ']').PadRight(8) + ' | ' + $env:LOGMSG) -Encoding UTF8"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.1. | :ToHex | Number of each exitcode
:ToHex
for /f "usebackq delims=" %%H in (`powershell -NoProfile -Command "'0x{0:X8}' -f %~1"`) do set "Hex=%%H"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.2. | :Stamp | Current date and time in the variable named by the first argument (AppStart or AppFinish)
:Stamp
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "(Get-Date).ToString('s')"`) do set "%~1=%%T"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.3. | :Detail | Adds the app (or Windows Update) with its own times in Data\update_detail.json
:Detail
set "RegRc=0"
if not exist "%ScriptsDir%\update_register.ps1" exit /b
powershell -NoProfile -ExecutionPolicy Bypass -File "%ScriptsDir%\update_register.ps1" -Folder "%DataDir%" -Target Detail -Type %~1 -Name "%~2" -Result %~3 -ExitCode %~4 -AppStart "%AppStart%" -AppFinish "%AppFinish%" -Language %LANG_ID% 2>nul
set "RegRc=%errorlevel%"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.4. | :FailDetail | Reads the installer message of the last failure (goes to Data\update_detail.json)
:FailDetail
set "Detail="
set "WgLog="
for /f "delims=" %%G in ('dir /b /o-d "%WgDir%\WinGet-*.log" 2^>nul') do if not defined WgLog set "WgLog=%WgDir%\%%G"
if not defined WgLog exit /b
for /f "usebackq delims=" %%M in (`findstr /i /c:"exit code" "%WgLog%"`) do set "Detail=%%M"
if not defined Detail exit /b
set "Detail=%Detail:"='%"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.5. | :Result | Decide of app status and write on log and detail file's
:Result
set "AppName=%~1"
set "Code=%~2"
if "%Code%"=="0" goto :ResOk
call :ToHex %Code%
if /i "%Hex%"=="0x8A15002B" goto :ResSkip
if /i "%Hex%"=="0x8A150109" goto :ResReboot
if /i "%Hex%"=="0x8A15010A" goto :ResReboot
if /i "%Hex%"=="0x8A15010B" goto :ResReboot
goto :ResFail

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.5.1. | :ResOk | Result: Ok
:ResOk
call :Log INFO "%M_APP% %AppName% %M_OK%"
call :Detail APP "%AppName%" OK 0
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.5.2. | :ResSkip | Result: Skip
:ResSkip
call :Log INFO "%M_APP% %AppName% %M_SKIP%"
call :Detail APP "%AppName%" SKIP %Hex%
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.5.3. | :ResReboot | Result: Reboot
:ResReboot
call :Log WARN "%M_APP% %AppName% %M_REBOOT%"
call :Detail APP "%AppName%" REBOOT %Hex%
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.5.4. | :ResFail | Result: Fail
:ResFail
set /a ErrCount+=1
echo.
echo %M_ERR_APP% %AppName%. %M_EXIT% %Hex%
call :Log ERROR "%M_ERR_APP% %AppName%. %M_EXIT% %Hex%"
call :FailDetail
call :Detail APP "%AppName%" ERROR %Hex%
if "%RegRc%"=="2" call :Log WARN "%M_NOFIX%"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.6. | :ResultWU | Exitcode to Windows Update and drivers
:ResultWU
set "Code=%~1"
if "%Code%"=="0" goto :WuOk
set /a ErrCount+=1
call :ToHex %Code%
echo.
echo %M_ERR_WU%. %M_EXIT% %Hex%
call :Log ERROR "%M_ERR_WU%. %M_EXIT% %Hex%"
set "Detail="
call :Detail WU "Windows Update / Drivers" ERROR %Hex%
if "%RegRc%"=="2" call :Log WARN "%M_NOFIX%"
exit /b
:WuOk
call :Log INFO "%M_WU_OK%"
call :Detail WU "Windows Update / Drivers" OK 0
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.7. | :UpdApp | Title for each app updated; apps that need administrator go to the queue

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::6.7.1. | :UpdApp
:UpdApp
echo.
echo ==============================================
echo %M_UPD%: %~3
echo ==============================================
echo.
call :Stamp AppStart
if not "%StepView%"=="1" goto :UpdDirect
powershell -NoProfile -ExecutionPolicy Bypass -File "%ScriptsDir%\update_run_app.ps1" -Id "%~1" -Source "%~2"
goto :UpdDone

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::6.7.2. | :UpdDirect
:UpdDirect
set "SrcOpt="
if not "%~2"=="-" set "SrcOpt=--source %~2"
winget upgrade --id "%~1" --exact %SrcOpt% --include-unknown --accept-package-agreements --accept-source-agreements --silent

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::6.7.3. | :UpdDone
:UpdDone
set "WgRc=%errorlevel%"
call :Stamp AppFinish
if "%WgRc%"=="0" goto :UpdResult
if "%IsAdmin%"=="1" goto :UpdResult
call :ToHex %WgRc%
if /i "%Hex%"=="0x8A15002B" goto :UpdResult
if /i "%Hex%"=="0x8A150109" goto :UpdResult
if /i "%Hex%"=="0x8A15010A" goto :UpdResult
if /i "%Hex%"=="0x8A15010B" goto :UpdResult
if /i "%Hex%"=="0x8A150056" goto :UpdResult
if /i "%Hex%"=="0x8A15007D" goto :UpdResult
goto :UpdQueue

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::6.7.4. | :UpdResult
:UpdResult
call :Result "%~3" %WgRc%
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::6.7.5. | :UpdQueue
:UpdQueue
>>"%QueueFile%" echo %~1^|%~2^|%~3
echo.
echo %M_APP% %~3 %M_QUEUED%
call :Log WARN "%M_APP% %~3 %M_QUEUED%"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.8. | :WingetRun | Lists the apps with updates using Scripts\update_list_apps.ps1

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.8.1. | :WingetRun
:WingetRun
set "ListFile=%TEMP%\upd_apps_%RunStart%.txt"
if exist "%ListFile%" del "%ListFile%" >nul 2>&1
if exist "%QueueFile%" del "%QueueFile%" >nul 2>&1
winget --version >nul 2>&1
if not errorlevel 1 goto :WgFound
echo.
echo %M_NOWG%
call :Log WARN "%M_NOWG%"
if exist "%ScriptsDir%\update_winget_fix.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%ScriptsDir%\update_winget_fix.ps1"
set "PATH=%PATH%;%LOCALAPPDATA%\Microsoft\WindowsApps"
winget --version >nul 2>&1
if not errorlevel 1 goto :WgFound
call :Stamp AppStart
call :Stamp AppFinish
call :Result "winget" 9009
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.8.2. | :WgFound
:WgFound
echo.
echo %M_CHECK%
echo.
if exist "%ScriptsDir%\update_list_apps.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%ScriptsDir%\update_list_apps.ps1" -OutFile "%ListFile%"
if exist "%ListFile%" goto :WgLoop
call :Log WARN "%M_FALLBACK%"
echo.
echo %M_FALLBACK%
call :Stamp AppStart
winget upgrade --all --include-unknown --accept-package-agreements --accept-source-agreements --silent
set "WgRc=%errorlevel%"
call :Stamp AppFinish
call :Result "winget upgrade --all" %WgRc%
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.8.3. | :WgFound
:WgLoop
set "AppCount=0"
for /f "usebackq tokens=1,2* delims=|" %%I in ("%ListFile%") do (
    set /a AppCount+=1
    call :UpdApp "%%I" "%%J" "%%K"
)
if "%AppCount%"=="0" call :Log INFO "%M_NOAPPS%"
del "%ListFile%" >nul 2>&1
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.9. | :AdminRun | Updates, as administrator, the apps that were queued
:AdminRun
if not exist "%QueueFile%" exit /b
for /f "usebackq tokens=1,2* delims=|" %%I in ("%QueueFile%") do call :UpdApp "%%I" "%%J" "%%K"
del "%QueueFile%" >nul 2>&1
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.10. | :WindowsRun | Windows Update and drivers, written on this same screen (Scripts\update_windows.ps1)
:WindowsRun
echo.
call :Stamp AppStart
powershell -NoProfile -ExecutionPolicy Bypass -File "%ScriptsDir%\update_windows.ps1"
set "WuRc=%errorlevel%"
call :Stamp AppFinish
call :ResultWU %WuRc%
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.11. | :Elapsed | Finish time and total time of the script (ex 03:45 min)
:Elapsed
for /f "usebackq tokens=1,2" %%A in (`powershell -NoProfile -Command "$f = Get-Date; $t = $f - [datetime]$env:StartIso; $f.ToString('s') + ' ' + ('{0:00}:{1:00}' -f [math]::Floor($t.TotalMinutes), $t.Seconds)"`) do (
    set "RunFinish=%%A"
    set "TotalTime=%%B min"
)
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.12. | :Report | Writes the final report (%ReportName%) next to the script, outside the Data folder
:Report
if exist "%ScriptsDir%\update_register.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%ScriptsDir%\update_register.ps1" -Folder "%DataDir%" -Target Report -RunStart "%RunStart%" -RunFinish "%RunFinish%" -TotalTime "%TotalTime%" -Language %LANG_ID% -OutFile "%ReportFile%" 2>nul
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.13. | :WatchStart / :WatchStop | Hidden helper that presses OK by itself on single-button message boxes of the installers

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.13.1. | :WatchStart 
:WatchStart
if exist "%StopFile%" del "%StopFile%" >nul 2>&1
if exist "%ScriptsDir%\update_autook.ps1" start "" /min powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%ScriptsDir%\update_autook.ps1" -StopFile "%StopFile%"
exit /b

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: 6.13.2. | :WatchStart 
:WatchStop
echo.>"%StopFile%"
exit /b
