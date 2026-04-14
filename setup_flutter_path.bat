@echo off
echo Flutter SDK Setup Helper
echo ========================
echo.

echo Checking for Flutter SDK in common locations...
set "FLUTTER_FOUND="

REM Check common Flutter installation paths
if exist "C:\flutter" (
    set "FLUTTER_FOUND=C:\flutter"
    echo Found Flutter at: C:\flutter
) else if exist "C:\Users\%USERNAME%\flutter" (
    set "FLUTTER_FOUND=C:\Users\%USERNAME%\flutter"
    echo Found Flutter at: C:\Users\%USERNAME%\flutter
) else if exist "C:\Program Files\flutter" (
    set "FLUTTER_FOUND=C:\Program Files\flutter"
    echo Found Flutter at: C:\Program Files\flutter
) else if exist "C:\src\flutter" (
    set "FLUTTER_FOUND=C:\src\flutter"
    echo Found Flutter at: C:\src\flutter
) else (
    echo Flutter SDK not found in common locations.
    echo.
    echo Please install Flutter from: https://flutter.dev/docs/get-started/install/windows
    echo Or specify your Flutter installation path manually.
    echo.
    set /p "CUSTOM_PATH=Enter your Flutter SDK path: "
    if exist "%CUSTOM_PATH%" (
        set "FLUTTER_FOUND=%CUSTOM_PATH%"
        echo Using custom Flutter path: %CUSTOM_PATH%
    ) else (
        echo Error: Path does not exist.
        pause
        exit /b 1
    )
)

echo.
echo Updating local.properties file...
(
echo # Flutter SDK location - automatically configured
echo flutter.sdk=%FLUTTER_FOUND%
echo flutter.versionName=1.0.0
echo flutter.versionCode=1
echo flutter.buildMode=debug
) > android\local.properties

echo local.properties updated successfully!
echo.
echo Testing Flutter installation...
"%FLUTTER_FOUND%\bin\flutter.bat" --version

if %errorlevel% equ 0 (
    echo.
    echo Flutter setup complete! You can now run:
    echo flutter pub get
    echo flutter run
) else (
    echo.
    echo Error: Flutter installation may be corrupted.
    echo Please reinstall Flutter from: https://flutter.dev/docs/get-started/install/windows
)

echo.
pause
