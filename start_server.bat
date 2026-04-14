@echo off
echo ====================================
echo Flutter Project Backend Setup
echo ====================================
echo.

echo Checking PHP installation...
php -v
if %errorlevel% neq 0 (
    echo ERROR: PHP is not installed or not in PATH
    echo Please install PHP and add it to your PATH
    pause
    exit /b 1
)

echo.
echo Checking if MySQL is running...
mysqladmin ping -h localhost -u root -p 2>nul
if %errorlevel% neq 0 (
    echo WARNING: MySQL may not be running
    echo Please ensure MySQL/MariaDB service is started
    echo.
    echo For XAMPP users:
    echo   1. Open XAMPP Control Panel
    echo   2. Start Apache and MySQL services
    echo.
    echo For WampServer users:
    echo   1. Start WampServer
    echo   2. Ensure icon is green
    echo.
)

echo.
echo Starting database setup...
cd /d "%~dp0php-backend"
php setup_database_enhanced.php

echo.
echo Testing API endpoints...
php test_api.php

echo.
echo ====================================
echo Setup Complete!
echo ====================================
echo.
echo Next Steps:
echo 1. Open: http://localhost/php-backend/admin/
echo 2. Login: admin@example.com / admin123
echo 3. Test API: http://localhost/php-backend/test_api.php
echo 4. Run Flutter: flutter run
echo.

pause
