@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1

rem Corrige o limite baixo da pilha da thread do FPGRARS em builds Rust.
rem Somente este processo e seus filhos recebem a variavel.
set "RUST_MIN_STACK=134217728"

set "FPGRARS_EXE="
if exist "%CD%\fpgrars.exe" set "FPGRARS_EXE=%CD%\fpgrars.exe"
if not defined FPGRARS_EXE for %%F in ("%CD%\fpgrars*unb*.exe") do if exist "%%~fF" set "FPGRARS_EXE=%%~fF"
if not defined FPGRARS_EXE for %%F in ("%CD%\fpgrars*.exe") do if exist "%%~fF" set "FPGRARS_EXE=%%~fF"

if not defined FPGRARS_EXE (
    echo FPGRARS nao encontrado.
    echo Copie o executavel FPGRARS da UnB para esta pasta e tente novamente.
    popd
    pause
    exit /b 1
)

set "PROGRAMA=MAIN_V32.asm"
if /i "%~1"=="--teste" set "PROGRAMA=TESTE_FPGRARS.asm"
echo Executando %PROGRAMA% com pilha Rust de 128 MiB...
"%FPGRARS_EXE%" "%PROGRAMA%"
set "RESULTADO=%ERRORLEVEL%"
echo.
echo FPGRARS encerrou com codigo %RESULTADO%.
if not "%RESULTADO%"=="0" echo Se houve crash, envie a mensagem acima.
popd
pause
exit /b %RESULTADO%
