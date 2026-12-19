@echo off
rem Builds the release files after the VS build (preset release): mod zip, source zip, dll copy.
rem The text files in the mod zip carry the mod name, so they never conflict with other mods in MO2.
setlocal
for /f "tokens=4 delims=() " %%v in ('findstr /b /c:"project(SaveGuardNG VERSION" "%~dp0CMakeLists.txt"') do set VER=%%v
if "%VER%"=="" (echo version not found in CMakeLists.txt & exit /b 1)
set ROOT=%~dp0
set DLL=%ROOT%build\release\SaveGuardNG.dll
if not exist "%DLL%" (echo SaveGuardNG.dll not found - build first & exit /b 1)
set OUT=%ROOT%releases\%VER%
set CL=%OUT%\SaveGuardNG-%VER%-CHANGELOG.txt
if not exist "%CL%" (echo %CL% missing & exit /b 1)
set STAGE=%TEMP%\sgng_pkg_%VER%
if exist "%STAGE%" rmdir /s /q "%STAGE%"
mkdir "%STAGE%\SKSE\Plugins"
copy /y "%DLL%" "%STAGE%\SKSE\Plugins\" >nul
copy /y "%CL%" "%STAGE%\SaveGuardNG-CHANGELOG.txt" >nul
copy /y "%ROOT%LICENSE" "%STAGE%\SaveGuardNG-LICENSE.txt" >nul
powershell -NoProfile -Command "Compress-Archive -Force -Path '%STAGE%\*' -DestinationPath '%OUT%\SaveGuardNG-%VER%.zip'"
powershell -NoProfile -Command "$r='%ROOT%'.TrimEnd('\'); $f=@('CMakeLists.txt','CMakePresets.json','LICENSE','README.md','vcpkg.json','vcpkg-configuration.json','include','src') | ForEach-Object { Join-Path $r $_ }; Compress-Archive -Force -Path $f -DestinationPath '%OUT%\SaveGuardNG-%VER%-source.zip'"
copy /y "%DLL%" "%OUT%\SaveGuardNG_%VER%.dll" >nul
rmdir /s /q "%STAGE%"
echo Done: %OUT%
dir /b "%OUT%"
