@echo off
rem Local Windows build of the fork: bn_access_build.cmd [configure|compile]
rem Without an argument it does both. The settings are those of upstream's own
rem Windows job in .github/workflows/build.yml; compare the two after a merge.
rem Needs Visual Studio Build Tools, vcpkg in C:\vcpkg and ccache 4.9 in
rem C:\Tools\ccache-4.9. A newer ccache fails on the tests (error C1010).
setlocal
cd /d "%~dp0.."

for /f "usebackq delims=" %%i in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -products * -latest -property installationPath`) do set "VS=%%i"
call "%VS%\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1

set "VCPKG_ROOT=C:\vcpkg"
set "VCPKG_OVERLAY_TRIPLETS=%CD%\.github\vcpkg_triplets"
set "PATH=C:\Tools\ccache-4.9;%PATH%"
set "CCACHE_BASEDIR=%CD%"
set "CCACHE_SLOPPINESS=include_file_ctime,include_file_mtime,time_macros,pch_defines"
set "CCACHE_NOHASHDIR=1"
set "CCACHE_COMPILERCHECK=content"
set "BUILD=out\build\windows-tiles-sounds-x64-msvc"

if not "%~1"=="compile" (
  cmake -G Ninja -S . -B "%BUILD%" ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DCMAKE_PROJECT_INCLUDE_BEFORE="%CD%/build-scripts/windows-tiles-sounds-x64-msvc.cmake" ^
    -DCMAKE_TOOLCHAIN_FILE="%CD%/build-scripts/MSVC.cmake" ^
    -DVCPKG_TARGET_TRIPLET=x64-windows-static ^
    -DDYNAMIC_LINKING=False -DCURSES=False ^
    -DTILES=True -DSOUND=True -DTESTS=True -DRELEASE=OFF ^
    -DCATA_MSVC_FAST_LINK=ON -DCATA_FORMAT_TARGETS=OFF ^
    -DCMAKE_INSTALL_MESSAGE=NEVER || exit /b 1
)
if "%~1"=="configure" exit /b 0

rem Four jobs: the Lua binding sources take gigabytes each, and ten freeze the laptop.
cmake --build "%BUILD%" --target cataclysm-bn-tiles cata_test-tiles --parallel 4
rem A link that fails on a running game answers -1, which "if errorlevel 1" misses.
if %errorlevel% neq 0 exit /b 1
