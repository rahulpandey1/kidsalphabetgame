@echo off
setlocal enabledelayedexpansion

:: Set the path to pubspec.yaml
set "PUBSPEC=pubspec.yaml"

if not exist "%PUBSPEC%" (
    echo Error: %PUBSPEC% not found! Make sure you run this from the project root.
    pause
    exit /b 1
)

echo Reading current version...

:: Find the line containing "version: "
for /f "tokens=1,2 delims=: " %%a in ('findstr /r "^version:" %PUBSPEC%') do (
    set "VERSION_LINE=%%b"
)

if "%VERSION_LINE%"=="" (
    echo Error: Could not find version in %PUBSPEC%
    pause
    exit /b 1
)

:: Split version and build number (e.g., 1.0.4+5 -> 1.0.4 and 5)
for /f "tokens=1,2 delims=+" %%a in ("%VERSION_LINE%") do (
    set "VER=%%a"
    set "BUILD=%%b"
)

:: Split version into major, minor, patch (e.g., 1.0.4 -> 1, 0, 4)
for /f "tokens=1,2,3 delims=." %%a in ("%VER%") do (
    set "MAJOR=%%a"
    set "MINOR=%%b"
    set "PATCH=%%c"
)

:: Increment the build number
set /a NEW_BUILD=%BUILD% + 1

:: Option: You can also increment the patch version if you prefer
:: set /a NEW_PATCH=%PATCH% + 1
set "NEW_VERSION=%MAJOR%.%MINOR%.%PATCH%+%NEW_BUILD%"

echo Current version: %VERSION_LINE%
echo New version:     %NEW_VERSION%

:: Create a temporary file to store the updated pubspec
set "TEMP_PUBSPEC=pubspec.yaml.tmp"
if exist "%TEMP_PUBSPEC%" del "%TEMP_PUBSPEC%"

:: Use a loop to write the new file, replacing the version line
for /f "tokens=1* delims=]" %%a in ('findinit /n /r ".*" "%PUBSPEC%"') do (
    set "line=%%b"
    if "!line!"=="" (
        echo. >> "%TEMP_PUBSPEC%"
    ) else (
        echo !line! | findstr /r "^version:" >nul
        if errorlevel 1 (
            echo !line! >> "%TEMP_PUBSPEC%"
        ) else (
            echo version: %NEW_VERSION% >> "%TEMP_PUBSPEC%"
        )
    )
)

:: Simple replacement check using powershell as it is more reliable for file editing in batch
powershell -Command "(Get-Content %PUBSPEC%) -replace '^version:.*', 'version: %NEW_VERSION%' | Set-Content %PUBSPEC%"

echo.
echo Version updated successfully in %PUBSPEC%
echo.
echo Starting Flutter Build (App Bundle)...
echo.

call flutter build appbundle --release

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ----------------------------------------------------
    echo ERROR: Flutter build failed!
    echo ----------------------------------------------------
    pause
    exit /b %ERRORLEVEL%
)

echo.
echo ----------------------------------------------------
echo SUCCESS!
echo New version: %NEW_VERSION%
echo Output path: build\app\outputs\bundle\release\app-release.aab
echo ----------------------------------------------------
echo.
pause
