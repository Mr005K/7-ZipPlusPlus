@echo off
rem Sets up the MSVC environment for a given arch, then runs the rest of the
rem command line.  Usage:  vcenv.cmd <vcvars-arch> <command...>
setlocal EnableExtensions

set "PF86=%ProgramFiles(x86)%"
set "VSWHERE=%PF86%\Microsoft Visual Studio\Installer\vswhere.exe"

if not exist "%VSWHERE%" (
  echo vswhere.exe not found at "%VSWHERE%"
  exit /b 1
)

rem vswhere must be invoked through %VSWHERE%, never inlined: the literal path
rem contains "(x86)", and that closing parenthesis would end the for-block early.
set "InstallDir="
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "InstallDir=%%i"

if not defined InstallDir (
  echo No Visual Studio installation with the C++ toolset was found.
  exit /b 1
)

set "VCVARS=%InstallDir%\VC\Auxiliary\Build\vcvarsall.bat"
if not exist "%VCVARS%" (
  echo vcvarsall.bat not found at "%VCVARS%"
  exit /b 1
)

set "VCARCH=%1"
shift

call "%VCVARS%" %VCARCH% >nul
if errorlevel 1 (
  echo Failed to initialise the %VCARCH% build environment.
  exit /b 1
)

rem Re-assemble the remaining arguments.
set "CMDLINE=%1"
:loop
shift
if "%1" == "" goto run
set "CMDLINE=%CMDLINE% %1"
goto loop

:run
%CMDLINE%
exit /b %ERRORLEVEL%
