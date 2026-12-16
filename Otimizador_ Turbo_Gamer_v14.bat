@echo off
chcp 65001 >nul
setlocal EnableExtensions
set "VER=14.0"
title OTIMIZADOR TURBO GAMER v%VER% - Claudio Almeida.CAAS
color 02
mode con: cols=95 lines=52

:: ================= CONFIGURACAO =================
set "BASE=%~dp0"
set "LOG=%BASE%turbo_gamer_log.txt"
set "BKPDIR=%BASE%backup_turbo"
set "BKPREG=%BKPDIR%\registro.txt"
set "BKPSVC=%BKPDIR%\servicos.txt"
set "BKPPLAN=%BKPDIR%\plano_energia.txt"
set "GUID_ULT=e9a42b02-d5df-448d-aa00-03f14749eb61"
set "GUID_MYULT=99999999-9999-9999-9999-999999999999"
set "GUID_HIGH=8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"

:: ================= CHECAGEM DE ADMIN =================
net session >nul 2>&1
if errorlevel 1 (
    echo.
    echo [!] ERRO: execute como Administrador.
    echo Pressione qualquer tecla para sair...
    pause >nul
    exit /b 1
)

:: ================= DIAGNOSTICO INICIAL (PowerShell, sem WMIC) =================
set "OS=Desconhecido"
for /f "usebackq delims=" %%a in (`powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).Caption"`) do set "OS=%%a"

set "RAMGB=?"
for /f "usebackq delims=" %%a in (`powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)"`) do set "RAMGB=%%a"

set "ISLAPTOP=0"
for /f "usebackq delims=" %%a in (`powershell -NoProfile -Command "if (Get-CimInstance Win32_Battery) {1} else {0}"`) do set "ISLAPTOP=%%a"

goto MENU

:: ================= MENU =================
:MENU
cls
echo.
echo     ██████╗ ████████╗ ██████╗ 
echo    ██╔═══██╗╚══██╔══╝██╔════╝ 
echo    ██║   ██║   ██║   ██║  ███╗
echo    ██║   ██║   ██║   ██║   ██║
echo    ╚██████╔╝   ██║   ╚██████╔╝
echo     ╚═════╝    ╚═╝    ╚═════╝ 
echo.
echo    O T G  -  OTIMIZADOR TURBO GAMER  v%VER%
echo.
echo  ==================================================================
echo   Usuario  : %username%    ^|   Sistema: %OS%
echo   Maquina  : %computername% ^|   RAM    : %RAMGB% GB   Notebook: %ISLAPTOP%
echo  ==================================================================
echo.
echo   [1]  Diagnostico Detalhado Completo (SYSTEMINFO)
echo   [2]  Aplicar Otimizacao Gamer (Energia, Game Mode, CPU)
echo   [3]  Limpeza Deep Clean (com confirmacao dos itens de risco)
echo   [4]  Ajustar Visual para Desempenho (Interface)
echo   [5]  Reiniciar Windows Explorer
echo   [6]  RESTAURAR TUDO (desfaz alteracoes usando o backup)
echo   [7]  Manutencao e Seguranca (SFC, DISM, CHKDSK, MSRT)
echo   [8]  Reduzir Telemetria (Privacidade)
echo   [9]  Limpeza de Cache Windows Update
echo   [10] Programas de Inicializacao
echo   [11] Otimizacao de Disco (TRIM SSD / Desfragmentar HDD)
echo   [12] GPU Scheduling (HAGS) e Tela Cheia Exclusiva
echo   [13] Rede para Jogos Online (Nagle)
echo   [14] Servicos em Segundo Plano (com restauracao)
echo   [15] Ver Log de Alteracoes
echo   [A]  Ajuda / Explicacao das Opcoes
echo   [0]  Sair
echo.
echo  ==================================================================
set "opcao="
set /p "opcao=Escolha uma opcao: "

if "%opcao%"=="1" goto DIAGNOSTICO
if "%opcao%"=="2" goto OTIMIZAR
if "%opcao%"=="3" goto LIMPEZA
if "%opcao%"=="4" goto VISUAL
if "%opcao%"=="5" goto EXPLORER
if "%opcao%"=="6" goto REVERTER
if "%opcao%"=="7" goto MANUTENCAO
if "%opcao%"=="8" goto REDE_TWEAKS
if "%opcao%"=="9" goto WINUPDATE
if "%opcao%"=="10" goto STARTUP_MGR
if "%opcao%"=="11" goto DISK_OPT
if "%opcao%"=="12" goto GPU_OPT
if "%opcao%"=="13" goto NET_ADV
if "%opcao%"=="14" goto SERVICE_MGR
if "%opcao%"=="15" goto VERLOG
if /i "%opcao%"=="A" goto AJUDA
if "%opcao%"=="0" exit /b 0
echo.
echo [!] Opcao invalida.
timeout /t 1 /nobreak >nul
goto MENU

:: ================= AJUDA =================
:AJUDA
cls
echo ==================================================================
echo                       AJUDA - OPCOES DO MENU
echo ==================================================================
echo.
echo  1  Diagnostico: coleta dados tecnicos via SYSTEMINFO.
echo  2  Otimizacao Gamer: ponto de restauracao opcional, plano de energia
echo     Desempenho Maximo, Game Mode, prioridade de CPU e limpa DNS.
echo  3  Deep Clean: Temp e lixeira sempre. Prefetch, shader cache e logs
echo     de eventos so se voce confirmar.
echo  4  Visual: abre as opcoes de desempenho da interface.
echo  5  Explorer: reinicia a interface grafica.
echo  6  Restaurar: volta registro, servicos e plano de energia ao estado
echo     salvo antes da PRIMEIRA alteracao feita pelo programa.
echo  7  Manutencao: SFC, DISM, CHKDSK online ou no proximo boot, MSRT.
echo  8  Telemetria: desativa DiagTrack e dmwappushservice (privacidade).
echo  9  Cache Windows Update: limpa downloads travados.
echo  10 Inicializacao: lista programas que iniciam com o Windows.
echo  11 Disco: TRIM em SSD ou desfragmentacao em HD.
echo  12 GPU: HAGS e Tela Cheia Exclusiva para reduzir input lag.
echo  13 Rede: desativa Nagle nos adaptadores fisicos ativos.
echo  14 Servicos: desativa Fax, Spooler ou Xbox, e permite restaurar.
echo  15 Log: historico das alteracoes feitas pelo programa.
echo.
echo  Backups ficam em: %BKPDIR%
echo.
pause
goto MENU

:: ================= 1 - DIAGNOSTICO =================
:DIAGNOSTICO
cls
echo [!] Coletando informacoes detalhadas do sistema...
echo.
echo ------------------------------------------------------------------
systeminfo
echo ------------------------------------------------------------------
echo [+] Fim do relatorio.
call :LOGMSG "Diagnostico completo executado."
pause
goto MENU

:: ================= 2 - OTIMIZACAO GAMER =================
:OTIMIZAR
cls
echo ==================================================================
echo                   APLICANDO OTIMIZACAO GAMER
echo ==================================================================
echo.
echo [1/5] Criar um Ponto de Restauracao do sistema antes? S/N
set "confirmar="
set /p "confirmar=> "
if /i "%confirmar%"=="S" call :RESTOREPOINT

echo.
echo [2/5] Configurando plano de energia...
call :POWERPLAN

echo.
echo [3/5] Game Mode e prioridade de CPU...
call :SAVEVAL "HKCU\Software\Microsoft\GameBar" "AllowAutoGameMode"
call :SAVEVAL "HKCU\Software\Microsoft\GameBar" "AutoGameModeEnabled"
call :SAVEVAL "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation"
reg add "HKCU\Software\Microsoft\GameBar" /v "AllowAutoGameMode" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\GameBar" /v "AutoGameModeEnabled" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 38 /f >nul 2>&1
echo [+] Game Mode e prioridade de CPU ajustados.

echo.
echo [4/5] Limpando cache DNS...
ipconfig /flushdns >nul 2>&1
echo [+] Cache DNS limpo.

echo.
echo [5/5] Finalizando...
timeout /t 1 /nobreak >nul
echo.
echo ==================================================================
echo [+] OTIMIZACAO GAMER APLICADA!
echo ==================================================================
call :LOGMSG "Otimizacao Gamer aplicada (energia, Game Mode, prioridade CPU, DNS)."
pause
goto MENU

:: ================= 3 - LIMPEZA =================
:LIMPEZA
cls
echo ==================================================================
echo                       LIMPEZA DEEP CLEAN
echo ==================================================================
echo.
echo Temp e lixeira serao sempre limpos. Confirme os itens abaixo:
echo.
set "lp="
set "ls="
set "le="
set /p "lp=Limpar Prefetch? Pode deixar a 1a abertura dos jogos mais lenta. S/N > "
set /p "ls=Limpar Shader Cache? Pode causar travadinhas na 1a abertura. S/N > "
set /p "le=Limpar Logs de Eventos? Apaga historico de diagnostico. S/N > "
echo.
echo [!] Limpando...
del /f /s /q "%temp%\*.*" >nul 2>&1
for /d %%i in ("%temp%\*") do rd /s /q "%%i" >nul 2>&1
del /f /s /q "%SystemRoot%\Temp\*.*" >nul 2>&1
for /d %%i in ("%SystemRoot%\Temp\*") do rd /s /q "%%i" >nul 2>&1
powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1
if /i "%lp%"=="S" del /f /s /q "%SystemRoot%\Prefetch\*.*" >nul 2>&1
if /i "%ls%"=="S" del /f /s /q "%LocalAppData%\Microsoft\DirectX Shader Cache\*.*" >nul 2>&1
if /i "%le%"=="S" for %%L in (Setup System Application) do wevtutil cl %%L >nul 2>&1
echo [+] Limpeza concluida!
call :LOGMSG "Deep Clean executado. Prefetch=%lp% Shaders=%ls% Eventos=%le%"
pause
goto MENU

:: ================= 4 - VISUAL =================
:VISUAL
start "" SystemPropertiesPerformance.exe
call :LOGMSG "Abertas as opcoes de desempenho visual."
goto MENU

:: ================= 5 - EXPLORER =================
:EXPLORER
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 2 /nobreak >nul
start "" explorer.exe
call :LOGMSG "Windows Explorer reiniciado."
goto MENU

:: ================= 6 - RESTAURAR TUDO =================
:REVERTER
cls
echo ==================================================================
echo                     RESTAURAR ALTERACOES
echo ==================================================================
echo.
if not exist "%BKPREG%" if not exist "%BKPSVC%" if not exist "%BKPPLAN%" (
    echo [!] Nenhum backup encontrado. Ainda nao ha o que restaurar.
    pause
    goto MENU
)
echo Isso volta registro, servicos e plano de energia ao estado salvo
echo antes da primeira alteracao feita por este programa.
echo.
set "rc="
set /p "rc=Confirmar restauracao? S/N > "
if /i not "%rc%"=="S" goto MENU
call :RESTORE_ALL
call :RESTORE_SVC
call :RESTORE_PLAN
del /q "%BKPREG%" "%BKPSVC%" "%BKPPLAN%" >nul 2>&1
echo.
echo [+] Restauracao concluida. Reinicie o PC para aplicar tudo.
call :LOGMSG "Restauracao completa a partir do backup."
pause
goto MENU

:: ================= 7 - MANUTENCAO =================
:MANUTENCAO
cls
echo ==================================================================
echo                    MANUTENCAO E SEGURANCA
echo ==================================================================
echo.
echo [1] SFC /scannow (repara arquivos do sistema)
echo [2] DISM /RestoreHealth (repara a imagem do Windows)
echo [3] CHKDSK online /scan (rapido, nao precisa reiniciar)
echo [4] Agendar verificacao do disco C: no proximo boot
echo [5] MSRT Microsoft (remocao de software mal-intencionado)
echo [0] Voltar ao Menu
echo.
set "manut="
set /p "manut=Escolha uma opcao: "
if "%manut%"=="0" goto MENU
if "%manut%"=="1" (
    sfc /scannow
    call :LOGMSG "SFC Scannow executado."
    pause
    goto MANUTENCAO
)
if "%manut%"=="2" (
    DISM /Online /Cleanup-Image /RestoreHealth
    call :LOGMSG "DISM RestoreHealth executado."
    pause
    goto MANUTENCAO
)
if "%manut%"=="3" (
    chkdsk C: /scan
    call :LOGMSG "CHKDSK /scan executado em C:."
    pause
    goto MANUTENCAO
)
if "%manut%"=="4" (
    fsutil dirty set C: >nul 2>&1
    echo [+] Verificacao do disco C: agendada para o proximo boot.
    call :LOGMSG "Verificacao de disco C: agendada para o proximo boot."
    pause
    goto MANUTENCAO
)
if "%manut%"=="5" (
    start "" mrt.exe
    call :LOGMSG "MSRT aberto."
    goto MANUTENCAO
)
goto MANUTENCAO

:: ================= 8 - TELEMETRIA =================
:REDE_TWEAKS
cls
echo ==================================================================
echo                  REDUZIR TELEMETRIA (PRIVACIDADE)
echo ==================================================================
echo.
call :SETSVC DiagTrack
call :SETSVC dmwappushservice
echo [+] Servicos de telemetria desativados. Backup salvo para restauracao.
echo.
echo [i] Isto melhora privacidade. Nao reduz o ping de forma mensuravel.
echo     Para latencia em jogos online use a opcao 13.
call :LOGMSG "Telemetria reduzida (DiagTrack e dmwappushservice desativados)."
pause
goto MENU

:: ================= 9 - WINDOWS UPDATE =================
:WINUPDATE
cls
echo [!] Parando servicos do Windows Update...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
echo [!] Removendo arquivos temporarios de atualizacao...
rd /s /q "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1
md "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1
echo [!] Reiniciando servicos...
net start wuauserv >nul 2>&1
net start bits >nul 2>&1
echo [+] Cache do Windows Update limpo!
call :LOGMSG "Cache do Windows Update limpo."
pause
goto MENU

:: ================= 10 - INICIALIZACAO =================
:STARTUP_MGR
cls
echo ==================================================================
echo            PROGRAMAS QUE INICIAM COM O WINDOWS
echo ==================================================================
echo.
powershell -NoProfile -Command "Get-CimInstance Win32_StartupCommand | Select-Object Name,Command,Location | Format-Table -AutoSize -Wrap"
echo.
echo Para desativar, use o Gerenciador de Tarefas na aba Inicializar.
set "abrirgt="
set /p "abrirgt=Abrir o Gerenciador de Tarefas agora? S/N > "
if /i "%abrirgt%"=="S" start "" taskmgr.exe
call :LOGMSG "Consulta de programas de inicializacao realizada."
pause
goto MENU

:: ================= 11 - DISCO =================
:DISK_OPT
cls
echo ==================================================================
echo                  OTIMIZACAO DE DISCO (TRIM / DESFRAG)
echo ==================================================================
echo.
powershell -NoProfile -Command "Get-PhysicalDisk | Select-Object DeviceId,FriendlyName,MediaType,@{Name='SizeGB';Expression={[math]::Round($_.Size/1GB,1)}} | Format-Table -AutoSize"
echo.
set "drv="
set /p "drv=Letra da unidade a otimizar (Enter = C): "
if not defined drv set "drv=C"
set "drv=%drv:~0,1%"
if not exist "%drv%:\" (
    echo [!] Unidade %drv%: nao encontrada.
    pause
    goto MENU
)
echo [!] Otimizando %drv%: (TRIM em SSD / Desfrag em HDD)...
defrag %drv%: /O
call :LOGMSG "Otimizacao de disco executada em %drv%:."
pause
goto MENU

:: ================= 12 - GPU / HAGS =================
:GPU_OPT
cls
echo ==================================================================
echo        GPU SCHEDULING (HAGS) E TELA CHEIA EXCLUSIVA
echo ==================================================================
echo.
echo [1] Ativar HAGS
echo [2] Desativar HAGS
echo [3] Desativar Otimizacoes de Tela Cheia (libera Fullscreen Exclusivo)
echo [4] Reativar Otimizacoes de Tela Cheia (padrao Windows)
echo [0] Voltar
echo.
set "gpuop="
set /p "gpuop=Escolha uma opcao: "
if "%gpuop%"=="0" goto MENU
if "%gpuop%"=="1" (
    call :GPU_SAVE
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d 2 /f >nul 2>&1
    echo [+] HAGS ativado. Reinicie o computador.
    call :LOGMSG "HAGS ativado."
    pause
)
if "%gpuop%"=="2" (
    call :GPU_SAVE
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d 1 /f >nul 2>&1
    echo [+] HAGS desativado. Reinicie o computador.
    call :LOGMSG "HAGS desativado."
    pause
)
if "%gpuop%"=="3" (
    call :GPU_SAVE
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_FSEBehaviorMode" /t REG_DWORD /d 2 /f >nul 2>&1
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_HonorUserFSEBehaviorMode" /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\System\GameConfigStore" /v "GameDVR_DXGIHonorFSEWindowsCompatible" /t REG_DWORD /d 1 /f >nul 2>&1
    echo [+] Otimizacoes de Tela Cheia desativadas.
    call :LOGMSG "Otimizacoes de tela cheia desativadas."
    pause
)
if "%gpuop%"=="4" (
    reg delete "HKCU\System\GameConfigStore" /v "GameDVR_FSEBehaviorMode" /f >nul 2>&1
    reg delete "HKCU\System\GameConfigStore" /v "GameDVR_HonorUserFSEBehaviorMode" /f >nul 2>&1
    reg delete "HKCU\System\GameConfigStore" /v "GameDVR_DXGIHonorFSEWindowsCompatible" /f >nul 2>&1
    echo [+] Padrao do Windows restaurado.
    call :LOGMSG "Otimizacoes de tela cheia restauradas ao padrao."
    pause
)
goto GPU_OPT

:: ================= 13 - REDE PARA JOGOS =================
:NET_ADV
cls
echo ==================================================================
echo            REDE PARA JOGOS ONLINE (ALGORITMO DE NAGLE)
echo ==================================================================
echo.
echo [i] Aplica somente nos adaptadores fisicos que estao ativos.
echo [i] Efeito pequeno e depende do jogo. Desfaca com a opcao 6.
echo.
for /f "usebackq delims=" %%g in (`powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object InterfaceGuid"`) do (
    call :SAVEVAL "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\%%g" "TcpAckFrequency"
    call :SAVEVAL "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\%%g" "TCPNoDelay"
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\%%g" /v "TcpAckFrequency" /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\%%g" /v "TCPNoDelay" /t REG_DWORD /d 1 /f >nul 2>&1
    echo [+] Adaptador %%g ajustado.
)
echo.
echo [+] Concluido. Reinicie o PC para aplicar totalmente.
call :LOGMSG "Nagle desativado nos adaptadores fisicos ativos."
pause
goto MENU

:: ================= 14 - SERVICOS =================
:SERVICE_MGR
cls
echo ==================================================================
echo         SERVICOS EM SEGUNDO PLANO (NAO ESSENCIAIS)
echo ==================================================================
echo.
echo [1] Desativar Fax
echo [2] Desativar Print Spooler (nao use se tiver impressora)
echo [3] Desativar Servicos Xbox
echo     ATENCAO: pode quebrar Game Pass, Microsoft Store e launchers.
echo [4] RESTAURAR todos os servicos ao estado original
echo [0] Voltar
echo.
set "svcop="
set /p "svcop=Escolha uma opcao: "
if "%svcop%"=="0" goto MENU
if "%svcop%"=="1" (
    call :SETSVC Fax
    echo [+] Fax desativado.
    call :LOGMSG "Servico Fax desativado."
    pause
)
if "%svcop%"=="2" (
    call :SETSVC Spooler
    echo [+] Print Spooler desativado.
    call :LOGMSG "Servico Print Spooler desativado."
    pause
)
if "%svcop%"=="3" (
    call :SETSVC XblAuthManager
    call :SETSVC XblGameSave
    call :SETSVC XboxNetApiSvc
    call :SETSVC XboxGipSvc
    echo [+] Servicos Xbox desativados.
    call :LOGMSG "Servicos Xbox desativados."
    pause
)
if "%svcop%"=="4" (
    call :RESTORE_SVC
    echo [+] Servicos restaurados. Reinicie o PC.
    call :LOGMSG "Servicos restaurados a partir do backup."
    pause
)
goto SERVICE_MGR

:: ================= 15 - LOG =================
:VERLOG
cls
echo ==================================================================
echo                  HISTORICO DE ALTERACOES
echo ==================================================================
echo.
if exist "%LOG%" (
    type "%LOG%"
) else (
    echo Nenhuma alteracao registrada ainda.
)
echo.
pause
goto MENU

:: ##################################################################
:: #                       SUBROTINAS (use CALL)                    #
:: ##################################################################

:: ----- Log -----
:LOGMSG
>>"%LOG%" echo [%date% %time%] %~1
goto :eof

:: ----- Ponto de restauracao com verificacao de resultado -----
:RESTOREPOINT
echo [i] Criando ponto de restauracao...
powershell -NoProfile -Command "try{Checkpoint-Computer -Description 'Turbo_Gamer_v14' -RestorePointType MODIFY_SETTINGS -WarningAction Stop -ErrorAction Stop; exit 0}catch{exit 1}" >nul 2>&1
if errorlevel 1 (
    echo [!] Nao foi possivel criar o ponto. Protecao do sistema desligada
    echo     ou ja existe um ponto criado nas ultimas 24 horas.
    call :LOGMSG "Ponto de restauracao NAO criado."
) else (
    echo [+] Ponto de restauracao criado.
    call :LOGMSG "Ponto de restauracao criado."
)
goto :eof

:: ----- Plano de energia: backup do plano atual e ativacao -----
:POWERPLAN
if exist "%BKPPLAN%" goto :PP_APPLY
if not exist "%BKPDIR%" md "%BKPDIR%"
set "PREV="
for /f "tokens=2 delims=:(" %%a in ('powercfg /getactivescheme') do if not defined PREV set "PREV=%%a"
if not defined PREV goto :PP_APPLY
set "PREV=%PREV: =%"
>"%BKPPLAN%" echo %PREV%
:PP_APPLY
if not "%ISLAPTOP%"=="1" goto :PP_ULT
echo [!] Notebook detectado. Desempenho Maximo gasta muita bateria.
set "usarult="
set /p "usarult=Usar mesmo assim? S/N (N = Alto Desempenho) > "
if /i "%usarult%"=="S" goto :PP_ULT
powercfg /setactive %GUID_HIGH% >nul 2>&1
echo [+] Plano Alto Desempenho ativado.
call :LOGMSG "Plano Alto Desempenho ativado (notebook)."
goto :eof
:PP_ULT
powercfg /setactive %GUID_MYULT% >nul 2>&1
if not errorlevel 1 goto :PP_OK
powercfg -duplicatescheme %GUID_ULT% %GUID_MYULT% >nul 2>&1
powercfg /setactive %GUID_MYULT% >nul 2>&1
if not errorlevel 1 goto :PP_OK
powercfg /setactive %GUID_HIGH% >nul 2>&1
echo [i] Desempenho Maximo indisponivel. Usando Alto Desempenho.
call :LOGMSG "Plano Alto Desempenho ativado (Ultimate indisponivel)."
goto :eof
:PP_OK
echo [+] Plano Desempenho Maximo ativado.
call :LOGMSG "Plano Desempenho Maximo ativado."
goto :eof

:RESTORE_PLAN
if not exist "%BKPPLAN%" goto :eof
set "PREV="
set /p PREV=<"%BKPPLAN%"
if defined PREV powercfg /setactive %PREV% >nul 2>&1
goto :eof

:: ----- Registro: salva valor original (so na primeira vez) -----
:: Uso: call :SAVEVAL "CHAVE" "NOME"
:SAVEVAL
if not exist "%BKPDIR%" md "%BKPDIR%"
if exist "%BKPREG%" findstr /b /c:"%~1|%~2|" "%BKPREG%" >nul 2>&1 && goto :eof
setlocal EnableDelayedExpansion
set "T="
set "D="
for /f "tokens=2,*" %%A in ('reg query "%~1" /v "%~2" 2^>nul ^| findstr /i /c:"%~2"') do (
    set "T=%%A"
    set "D=%%B"
)
if defined T (
    >>"%BKPREG%" echo %~1^|%~2^|!T!^|!D!
) else (
    >>"%BKPREG%" echo %~1^|%~2^|ABSENT
)
endlocal
goto :eof

:: ----- Registro: restaura tudo que foi salvo -----
:RESTORE_ALL
if not exist "%BKPREG%" goto :eof
for /f "usebackq tokens=1-4 delims=|" %%a in ("%BKPREG%") do (
    if /i "%%c"=="ABSENT" (
        reg delete "%%a" /v "%%b" /f >nul 2>&1
    ) else (
        reg add "%%a" /v "%%b" /t %%c /d "%%d" /f >nul 2>&1
    )
)
goto :eof

:: ----- GPU: salva valores originais -----
:GPU_SAVE
call :SAVEVAL "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode"
call :SAVEVAL "HKCU\System\GameConfigStore" "GameDVR_FSEBehaviorMode"
call :SAVEVAL "HKCU\System\GameConfigStore" "GameDVR_HonorUserFSEBehaviorMode"
call :SAVEVAL "HKCU\System\GameConfigStore" "GameDVR_DXGIHonorFSEWindowsCompatible"
goto :eof

:: ----- Servicos: salva tipo de inicializacao (so na primeira vez) -----
:: Uso: call :SAVESVC NomeDoServico
:SAVESVC
if not exist "%BKPDIR%" md "%BKPDIR%"
if exist "%BKPSVC%" findstr /b /c:"%~1|" "%BKPSVC%" >nul 2>&1 && goto :eof
set "ST="
for /f "usebackq delims=" %%a in (`powershell -NoProfile -Command "try{(Get-Service -Name %~1 -ErrorAction Stop).StartType}catch{}"`) do set "ST=%%a"
if defined ST >>"%BKPSVC%" echo %~1^|%ST%
goto :eof

:: ----- Servicos: backup, para e desativa -----
:SETSVC
call :SAVESVC %~1
sc stop %~1 >nul 2>&1
sc config %~1 start= disabled >nul 2>&1
goto :eof

:: ----- Servicos: restaura todos do backup -----
:RESTORE_SVC
if not exist "%BKPSVC%" goto :eof
for /f "usebackq tokens=1,2 delims=|" %%a in ("%BKPSVC%") do (
    powershell -NoProfile -Command "Set-Service -Name %%a -StartupType %%b" >nul 2>&1
)
goto :eof
