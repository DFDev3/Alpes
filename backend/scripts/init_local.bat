@echo off
REM Windows initialization script for local Django development
REM This script sets up the database and initializes the project

echo.
echo ╔═════════════════════════════════════════╗
echo ║    🗄️  DATABASE SETUP INITIALIZATION     ║
echo ╚═════════════════════════════════════════╝
echo.

REM Check if virtual environment is activated
if not defined VIRTUAL_ENV (
    echo ✗ Virtual environment is not activated!
    echo Please activate your virtual environment first:
    echo   venv\Scripts\activate
    pause
    exit /b 1
)

echo ✓ Virtual environment detected: %VIRTUAL_ENV%
echo.

REM Check if manage.py exists
if not exist manage.py (
    echo ✗ manage.py not found!
    echo Please run this script from the backend directory.
    pause
    exit /b 1
)

echo Step 1: Checking database connection...
python manage.py setup_db 2>nul
if %errorlevel% neq 0 (
    echo ✗ Database check failed!
    echo.
    echo Make sure MySQL is running:
    echo   1. Open Services (services.msc)
    echo   2. Find "MySQL80" (or your version)
    echo   3. Right-click and select "Start"
    echo.
    pause
    exit /b 1
)

echo.
echo Step 2: Running database setup command...
python manage.py setup_db --create-superuser

if %errorlevel% equ 0 (
    echo.
    echo ╔═════════════════════════════════════════╗
    echo ║      ✓ SETUP COMPLETED SUCCESSFULLY      ║
    echo ╚═════════════════════════════════════════╝
    echo.
    echo 📝 Next steps:
    echo    1. Start dev server: python manage.py runserver
    echo    2. Visit http://localhost:8000/admin
    echo    3. Login with admin@alpesandes.com / admin123
    echo.
    pause
) else (
    echo.
    echo ✗ Setup failed! Check the errors above.
    pause
    exit /b 1
)

