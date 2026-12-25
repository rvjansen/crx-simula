@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "compiler=%~dp0build\simula.rxbin"
set "target="
set "flags="
set "cards="
set "module="
set "relink="
set "opt_mode=native"
set "opt_lib=."
set "opt_digits="

:options
for %%T in (--rxas --rxbin --run --native) do if "%~1"=="%%T" (
    if defined target goto usage
    set "target=%%T"
    goto next
)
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
if defined target if defined module goto usage
if defined target if defined relink goto usage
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
if "%target%"=="--run" set "out=%~dpn1.rxbin"
if "%target%"=="--rxbin" set "out=%~dpn1.rxbin"
if "%target%"=="--native" (
    set "out=%~dpn1.exe"
    where cl.exe >nul 2>nul || (
        echo Native output requires an x64 Visual Studio developer prompt with cl.exe on PATH 1>&2
        exit /b 1
    )
)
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
rxvm "%compiler%" -a --mode "%opt_mode%" --lib "%opt_lib%" %flags% "%src%" >"%work%\program.rxas"
if errorlevel 1 (
    type "%work%\program.rxas" 1>&2
    goto failed
)
set "product=%work%\program.rxas"
if not defined target goto publish
if "%target%"=="--rxas" goto publish
rxas.exe "%product%" || goto failed
set "product=%work%\program.rxbin"
if "%target%"=="--native" (
    rxforge.exe --lean --no-stdlib -s --cc cl -o "%work%\program.exe" "%product%" || goto failed
    set "product=%work%\program.exe"
)
:publish
move /y "%product%" "%out%" >nul || goto failed
set "result=0"
if not "%target%"=="--run" goto cleanup
rxvm "%out%"
set "result=%errorlevel%"
goto cleanup

:failed
set "result=1"
:cleanup
rmdir /s /q "%work%"
exit /b %result%

:usage
echo usage: simc [--rxas^|--rxbin^|--run^|--native] [--cards] [--sysin-cards] [--ibm-scope] [--ibm-labels] [--module^|--relink] [--lib directory] [--mode native^|decimal^|ibm370] [--digits 1..1000] source.sim [output] 1>&2
exit /b 2
