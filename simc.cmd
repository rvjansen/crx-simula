@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "compiler=%~dp0build\simula.rxbin"
set "flags="
set "cards="
set "module="
set "relink="
set "opt_mode=native"
set "opt_lib=."
set "opt_digits="

:options
if "%~1"=="--" (
    shift
    goto files
)
if "%~1"=="--cards" (
    set "cards=yes"
    goto next
)
for %%F in (--module --relink --ibm-labels --ibm-scope --sysin-cards) do if "%~1"=="%%F" (
    if "%%F"=="--module" set "module=yes"
    if "%%F"=="--relink" set "relink=yes"
    set "flags=%flags% %%F"
    goto next
)
for %%F in (mode lib digits) do if "%~1"=="--%%F" (
    if "%~2"=="" goto usage
    set "opt_%%F=%~2"
    shift
    goto next
)
set "arg1=%~1"
if "%arg1:~0,2%"=="--" goto usage
goto files

:next
shift
goto options

:files
if "%~1"=="" goto usage
if not "%~3"=="" goto usage
if defined relink if defined cards goto usage
if defined relink if defined module goto usage
set "src=%~f1"
if not exist "%src%" (
    echo Cannot read "%src%" 1>&2
    exit /b 1
)
if not exist "%compiler%" (
    echo Build "%compiler%" first. See README.md. 1>&2
    exit /b 1
)
set "out=%src%.rxas"
if /i "%~x1"==".sim" set "out=%~dpn1.rxas"
if defined module set "out=%~dpn1.smi"
if defined relink (
    set "out=%src%.linked.rxas"
    if /i "%~x1"==".rxas" set "out=%~dpn1.linked.rxas"
)
if not "%~2"=="" set "out=%~f2"
if /i "%src%"=="%out%" (
    echo Output would overwrite source 1>&2
    exit /b 2
)
if exist "%out%\" goto usage
if defined opt_digits set "flags=%flags% --digits "%opt_digits%""

rem Keep redirected bytes intact and publish only a successful compilation.
set "work=%out%.tmp.%RANDOM%.%RANDOM%"
mkdir "%work%" || exit /b 1
if defined cards (
    powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $enc=[Text.Encoding]::GetEncoding(28591); $lines=[IO.File]::ReadAllLines($env:src,$enc); for($i=0;$i -lt $lines.Length;$i++) { $lines[$i]=$lines[$i].Substring(0,[Math]::Min(72,$lines[$i].Length)) }; [IO.File]::WriteAllLines($env:work+'\cards',$lines,$enc)"
    if errorlevel 1 goto failed
    set "src=%work%\cards"
)
rxvm "%compiler%" -a --mode "%opt_mode%" --lib "%opt_lib%" %flags% "%src%" >"%work%\program"
if errorlevel 1 (
    type "%work%\program" 1>&2
    goto failed
)
move /y "%work%\program" "%out%" >nul || goto failed
set "result=0"
goto cleanup

:failed
set "result=1"
:cleanup
if exist "%work%\cards" del /q "%work%\cards"
if exist "%work%\program" del /q "%work%\program"
rmdir "%work%"
exit /b %result%

:usage
echo usage: simc [--cards] [--sysin-cards] [--ibm-scope] [--ibm-labels] [--module^|--relink] [--lib directory] [--mode native^|decimal^|ibm370] [--digits 1..1000] source.sim [output] 1>&2
exit /b 2
