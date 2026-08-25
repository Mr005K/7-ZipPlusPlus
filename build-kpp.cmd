@echo off
rem ===========================================================================
rem  7-Zip++ build script  (K-CORP)
rem
rem  Usage:  build-kpp.cmd [x64|x86|arm64] [all|fm|clean]
rem
rem    all    - every binary the installer needs (default)
rem    fm     - 7zFM.exe only, for quick iteration
rem    clean  - remove all build output
rem
rem  The 7-Zip makefiles do not track header dependencies, so this script always
rem  removes the per-project output directory before building. Skipping that
rem  leaves stale .obj files whenever a header changes.
rem
rem  7-Zip++ is a fork of 7-Zip by Igor Pavlov.
rem  Dark mode comes from Dark7zip / darkmodelib by ozone10.
rem ===========================================================================

cd /d "%~dp0"
setlocal EnableExtensions EnableDelayedExpansion

set "PLATFORM=%~1"
set "TARGET=%~2"

if "%PLATFORM%" == "" set "PLATFORM=x64"
if "%TARGET%" == "" set "TARGET=all"

if /i "%PLATFORM%" == "x64" (
  set "ARCH=x64"
) else if /i "%PLATFORM%" == "x86" (
  set "ARCH=x64_x86"
) else if /i "%PLATFORM%" == "arm64" (
  set "ARCH=x64_arm64"
) else (
  echo Unknown platform "%PLATFORM%" - use x64, x86 or arm64.
  exit /b 1
)

rem ---- Locate Visual Studio -------------------------------------------------
set "PF86=%ProgramFiles(x86)%"
set "VSWHERE=%PF86%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
  echo vswhere.exe not found - is Visual Studio installed?
  exit /b 1
)

rem vswhere must be invoked through %VSWHERE%, never inlined: the literal path
rem contains "(x86)", and that closing parenthesis would end the for-block early.
rem Invoking it by bare name from its own directory does not work either, since
rem NoDefaultCurrentDirectoryInExePath is set on many systems.
set "InstallDir="
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "InstallDir=%%i"

if not defined InstallDir (
  echo No Visual Studio installation with the C++ toolset was found.
  exit /b 1
)
set "VCVARS=%InstallDir%\VC\Auxiliary\Build\vcvarsall.bat"
if not exist "%VCVARS%" (
  echo vcvarsall.bat not found at "%VCVARS%".
  exit /b 1
)

rem ---- Source paths ---------------------------------------------------------
set "FM=CPP\7zip\UI\FileManager"
set "GUI=CPP\7zip\UI\GUI"
set "SFX=CPP\7zip\Bundles\SFXWin"
set "FMT=CPP\7zip\Bundles\Format7zF"
set "CONS=CPP\7zip\UI\Console"
set "SFXC=CPP\7zip\Bundles\SFXCon"
set "EXP=CPP\7zip\UI\Explorer"
set "DARK=DarkMode\7zRes"
set "OUT=build\%PLATFORM%"

rem ---- Clean ----------------------------------------------------------------
if /i "%TARGET%" == "clean" (
  echo Cleaning output folders...
  if exist "build" rmdir /S /Q "build"
  for %%D in (
    "%FM%" "%GUI%" "%SFX%" "%FMT%" "%CONS%" "%SFXC%" "%EXP%"
  ) do (
    if exist "%%~D\%PLATFORM%" rmdir /S /Q "%%~D\%PLATFORM%"
  )
  if exist "%EXP%\x86" rmdir /S /Q "%EXP%\x86"
  echo Clean complete.
  exit /b 0
)

if not exist "DarkMode\lib\src\Darkmodelib.cpp" (
  echo DarkMode\lib sources are missing - fetch the darkmodelib submodule:
  echo   git clone https://github.com/ozone10/win32-darkmodelib DarkMode\lib
  exit /b 1
)

call "%VCVARS%" %ARCH% >nul
if errorlevel 1 (
  echo Failed to initialise the %ARCH% build environment.
  exit /b 1
)

rem Both toolbar icon sets are compiled into 7zFM.exe under separate resource
rem IDs - 7-Zip's own artwork and the Fluent set from DarkMode\7zRes\icons - and
rem the theme decides which is used at run time. Nothing is copied over the
rem originals here; doing so is what made the vanilla theme show dark icons.

rem ---- Build ----------------------------------------------------------------
call :build "%FM%"   "7zFM.exe (file manager)"   || exit /b 1
if /i "%TARGET%" == "fm" goto collect

call :build "%GUI%"  "7zG.exe (GUI worker)"      || exit /b 1
call :build "%SFX%"  "7z.sfx"                    || exit /b 1
call :build "%FMT%"  "7z.dll (codecs)"           || exit /b 1
call :build "%CONS%" "7z.exe (console)"          || exit /b 1
call :build "%SFXC%" "7zCon.sfx"                 || exit /b 1
call :build "%EXP%"  "7-zip.dll (shell ext)"     || exit /b 1

rem A 32-bit shell extension too, so the context menu also appears in 32-bit
rem Explorer hosts and file dialogs on x64.
if /i "%PLATFORM%" == "x64" (
  call "%VCVARS%" x64_x86 >nul
  if exist "%EXP%\x86" rmdir /S /Q "%EXP%\x86"
  echo.
  echo === Compiling 7-zip.dll (32-bit shell ext)
  pushd "%EXP%"
  nmake >nul
  set "ERR=!ERRORLEVEL!"
  popd
  if not "!ERR!" == "0" (
    echo *** BUILD FAILED: 32-bit shell extension
    exit /b 1
  )
  call "%VCVARS%" %ARCH% >nul
)

:collect
rem ---- Collect output -------------------------------------------------------
if exist "%OUT%" rmdir /S /Q "%OUT%"
mkdir "%OUT%" 2>nul

for %%A in (
  "%FM%\%PLATFORM%\7zFM.exe"
  "%GUI%\%PLATFORM%\7zG.exe"
  "%SFX%\%PLATFORM%\7z.sfx"
  "%FMT%\%PLATFORM%\7z.dll"
  "%CONS%\%PLATFORM%\7z.exe"
  "%SFXC%\%PLATFORM%\7zCon.sfx"
  "%EXP%\%PLATFORM%\7-zip.dll"
) do if exist "%%~A" xcopy "%%~A" "%OUT%" /Y >nul

if /i "%PLATFORM%" == "x64" (
  if exist "%EXP%\x86\7-zip.dll" copy /Y "%EXP%\x86\7-zip.dll" "%OUT%\7-zip32.dll" >nul
)

echo.
echo Build complete: %OUT%
dir /b "%OUT%"
endlocal
exit /b 0

rem ---- Helper ---------------------------------------------------------------
:build
rem %1 = project directory, %2 = human readable name.
rem The name is kept in a variable and expanded with ! rather than %~2: it
rem contains parentheses, and those would terminate an if-block early.
set "PRJ=%~1"
set "WHAT=%~2"
echo.
echo === Compiling !WHAT!
if exist "!PRJ!\%PLATFORM%" rmdir /S /Q "!PRJ!\%PLATFORM%"
pushd "!PRJ!"
nmake > "%~dp0build-last.log" 2>&1
set "ERR=!ERRORLEVEL!"
popd
if not "!ERR!" == "0" (
  echo *** BUILD FAILED: !WHAT!
  echo     Compiler output follows ^(full log: build-last.log^):
  findstr /I /C:": error" /C:": fatal" /C:"warning C" "%~dp0build-last.log"
  exit /b 1
)
exit /b 0
