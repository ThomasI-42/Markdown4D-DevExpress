@echo off
setlocal

set "ROOT=%~dp0"
rem The install root carries brackets, so every expansion of it stays quoted.
if not defined STUDIO_ROOT set "STUDIO_ROOT=C:\Program Files (x86)\Embarcadero\Studio"

rem Newest supported Delphi first: 37.0 is Delphi 13, 23.0 is Delphi 12 Athens.
rem Set MARKDOWN4D_STUDIO to a version number to force one of them.
if defined MARKDOWN4D_STUDIO (
    set "STUDIO_BIN=%STUDIO_ROOT%\%MARKDOWN4D_STUDIO%\bin"
) else (
    for %%V in (37.0 23.0) do (
        if not defined STUDIO_BIN if exist "%STUDIO_ROOT%\%%V\bin\rsvars.bat" set "STUDIO_BIN=%STUDIO_ROOT%\%%V\bin"
    )
)

if not defined STUDIO_BIN (
    echo [build] No supported Delphi found under "%STUDIO_ROOT%".
    echo [build] Looked for 37.0 ^(Delphi 13^) and 23.0 ^(Delphi 12 Athens^).
    echo [build] Set MARKDOWN4D_STUDIO to a version number, or STUDIO_ROOT to another install root.
    exit /b 1
)

if not exist "%STUDIO_BIN%\rsvars.bat" (
    echo [build] rsvars.bat not found at "%STUDIO_BIN%".
    exit /b 1
)

set "MARKDOWN4D=%ROOT%Lib\Markdown4D"
if not exist "%MARKDOWN4D%\packages\Markdown4D.Core.dproj" (
    echo [build] Markdown4D not found at "%MARKDOWN4D%".
    echo [build] Run: git submodule update --init
    exit /b 1
)

echo [build] Using "%STUDIO_BIN%\rsvars.bat"
call "%STUDIO_BIN%\rsvars.bat"

set "TEST_PROJECT=%ROOT%Tests\Markdown4D.Vcl.DevExpress.Tests.dproj"
set "RESULTS_DIR=%ROOT%Tests\results"
if not exist "%RESULTS_DIR%" mkdir "%RESULTS_DIR%"

rem A failed suite does not stop the script: the rest of the sweep still runs,
rem and the script then ends with exit code 1.
set TESTS_FAILED=
for %%A in (Win32 Win64x) do (
    call :run_suite %%A
    if errorlevel 1 exit /b 1
)

for %%A in (Win32 Win64 Win64x) do (
    call :build_packages %%A
    if errorlevel 1 exit /b 1
)

if defined TESTS_FAILED (
    echo.
    echo === TESTS FAILED: see the suite results above ===
    exit /b 1
)

echo.
echo === Build succeeded ===
exit /b 0

:run_suite
echo.
echo === Building test suite ^(Debug, %1^) ===
msbuild "%TEST_PROJECT%" /t:Build /p:Config=Debug /p:Platform=%1 /v:m
if errorlevel 1 (
    echo.
    echo === TEST BUILD FAILED ^(%1^) ===
    exit /b 1
)

echo.
echo === Running test suite ^(%1^) ===
"%ROOT%Tests\%1\Debug\Markdown4D.Vcl.DevExpress.Tests.exe" -xml:"%RESULTS_DIR%\dunitx-devexpress-results-%1.xml" -exit:continue
if errorlevel 1 (
    echo === Test suite ^(%1^): failures reported ===
    set TESTS_FAILED=1
) else (
    echo === Test suite ^(%1^): all tests passed ===
)
exit /b 0

rem The packages go to build\ rather than to the shared folders of the IDE, so
rem this check never replaces the Markdown4D packages that are installed there.
rem The search path makes the compiler find the ones in build\ first.
:build_packages
setlocal
set "OUTPUT=%ROOT%build\%1"
set "DCC_UnitSearchPath=%OUTPUT%"
if not exist "%OUTPUT%" mkdir "%OUTPUT%"

echo.
echo === Building packages ^(Release, %1^) ===
for %%K in (
    "%MARKDOWN4D%\packages\Markdown4D.Core.dproj"
    "%MARKDOWN4D%\packages\Markdown4D.Vcl.dproj"
    "%ROOT%packages\Markdown4D.Vcl.DevExpress.dproj"
) do (
    msbuild "%%~K" /t:Build /p:Config=Release /p:Platform=%1 /p:DCC_BplOutput="%OUTPUT%" /p:DCC_DcpOutput="%OUTPUT%" /p:DCC_CBuilderOutput=None /v:m
    if errorlevel 1 (
        echo.
        echo === PACKAGE BUILD FAILED ^(%1^): %%~nxK ===
        exit /b 1
    )
)
exit /b 0
