@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

echo ================================================
echo ██████╗ ██████╗ ██╗      █████╗ ██████╗ ███████╗
echo ██╔══██╗██╔══██╗██║     ██╔══██╗██╔══██╗██╔════╝
echo ██████╔╝██████╔╝██║     ███████║██████╔╝███████╗
echo ██╔═══╝ ██╔══██╗██║     ██╔══██╗██╔══██╗╚════██║
echo ██║     ██████╔╝███████╗██║  ██║██████╔╝███████║
echo ╚═╝     ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═════╝ ╚══════╝
echo ================================================
echo        Version 0.0.4 - Powered by Fitri-HY
echo ================================================
echo.

:: --- STEP 1: Check Node.js and install latest if missing ---
echo [Step 1/5] Checking Node.js installation...
where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%v in ('node -v 2^>nul') do set "NODE_VER=%%v"
    echo [OK] Node.js is already installed: !NODE_VER!
    goto :after_step1
)

if exist "%ProgramFiles%\nodejs\node.exe" (
    set "PATH=%ProgramFiles%\nodejs;%PATH%"
    for /f "delims=" %%v in ('node -v 2^>nul') do set "NODE_VER=%%v"
    echo [OK] Node.js found in Program Files: !NODE_VER!
    goto :after_step1
)

echo [INFO] Node.js not found. Preparing automatic installation...

where winget >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'winget' is not available.
    echo Please update App Installer from Microsoft Store or install Node.js manually from https://nodejs.org
    pause
    exit /b 1
)

echo [PROCESS] Installing latest Node.js via winget...
winget install -e --id OpenJS.NodeJS --accept-source-agreements --accept-package-agreements
if %errorlevel% neq 0 (
    echo [ERROR] Node.js installation failed. Try running this script as Administrator.
    pause
    exit /b 1
)

call :refresh_path

where node >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] Node.js was installed, but a new CMD/Terminal window is required for PATH to take effect.
    pause
    exit /b 0
)

for /f "delims=" %%v in ('node -v 2^>nul') do set "NODE_VER=%%v"
echo [SUCCESS] Latest Node.js installed: !NODE_VER!

:after_step1
echo.

:: --- STEP 2: Check PostgreSQL, install if missing, configure & import SQL ---
echo [Step 2/5] Checking PostgreSQL installation...
set "PG_INSTALLED_NOW=0"
set "PG_FOUND=0"

call :detect_pg
if "!PG_FOUND!"=="1" goto :pg_ready

echo [INFO] PostgreSQL not found. Running automatic installation...
where winget >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'winget' is not available. Install PostgreSQL manually from https://www.postgresql.org/download/windows/
    pause
    exit /b 1
)

echo [PROCESS] Installing PostgreSQL via winget...
winget install -e --id PostgreSQL.PostgreSQL.17 --accept-source-agreements --accept-package-agreements --custom "--superpassword postgres --serverport 5432"
if %errorlevel% neq 0 (
    echo [ERROR] PostgreSQL installation failed. Run this script as Administrator.
    pause
    exit /b 1
)

set "PG_INSTALLED_NOW=1"
call :refresh_path
call :detect_pg

if "!PG_FOUND!"=="0" (
    echo [ERROR] PostgreSQL was installed, but binaries/folder were not detected. Reopen CMD as Administrator.
    pause
    exit /b 1
)

:pg_ready
call :ensure_pg_service

if "!PG_INSTALLED_NOW!"=="1" (
    echo [CONFIG] Configuring 'postgres' user password, creating database 'pb', and importing SQL files...
    call :configure_and_import_pg
    if errorlevel 1 (
        pause
        exit /b 1
    )
) else (
    echo [INFO] PostgreSQL already existed. Checking database 'pb' and SQL import status...
    call :ensure_existing_pg_db
    if errorlevel 1 (
        pause
        exit /b 1
    )
)

echo.

:: --- STEP 3: Copy .\server\.env.example to .\server\.env.local (keep original, skip if exists) ---
echo [Step 3/5] Preparing .\server\.env.local...
call :rename_server_env
if errorlevel 1 (
    pause
    exit /b 1
)

echo.

:: --- STEP 4: Run 'npm run install:all' (skip if already installed) ---
echo [Step 4/5] Checking dependencies for 'npm run install:all'...
call :run_install_all
if errorlevel 1 (
    pause
    exit /b 1
)

echo.

:: --- STEP 5: Verify .\public\assets & database connection, then run 'npm run dev:all' ---
echo [Step 5/5] Verifying prerequisites before 'npm run dev:all'...
call :check_public_assets
if errorlevel 1 (
    echo [STOP] Skipping 'npm run dev:all' because '.\public\assets' is missing.
    pause
    exit /b 1
)

call :check_db_connection
if errorlevel 1 (
    echo [STOP] Skipping 'npm run dev:all' because database verification failed.
    pause
    exit /b 1
)

echo [OK] All verifications succeeded.
call :run_dev_all
if errorlevel 1 (
    pause
    exit /b 1
)

echo.
echo ========================================================
echo   ALL STEPS COMPLETED
echo ========================================================
pause
exit /b 0


:: ========================================================
:: SUBROUTINES
:: ========================================================

:check_public_assets
set "ROOT_DIR=%~dp0"
if not exist "!ROOT_DIR!package.json" set "ROOT_DIR=.\"
set "ASSETS_DIR=!ROOT_DIR!public\assets"

if exist "!ASSETS_DIR!\" (
    echo [OK] Folder '.\public\assets' exists.
    exit /b 0
)

echo [WARNING] Folder '.\public\assets' does not exist.
echo [INFO] Please download the assets from https://github.com/fitri-hy/PBLabs/releases and place them in '.\public\assets'.
exit /b 1

:check_db_connection
call :detect_pg >nul 2>&1
call :ensure_pg_service >nul 2>&1

where psql >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'psql' is not available. Cannot verify database connection.
    exit /b 1
)

set "PGPASSWORD=postgres"
set "PGHOST=127.0.0.1"
set "PGPORT=5432"

echo [PROCESS] Testing connection to PostgreSQL database 'pb'...
psql -h 127.0.0.1 -p 5432 -U postgres -d pb -c "SELECT 1;" >nul 2>&1
set "DB_ERR=%errorlevel%"
set "PGPASSWORD="

if not "%DB_ERR%"=="0" (
    echo [ERROR] Failed to connect to database 'pb' on 127.0.0.1:5432 as user 'postgres'.
    echo [HINT] Ensure PostgreSQL service is running, password is 'postgres', and database 'pb' exists.
    exit /b 1
)

echo [OK] Database connection to 'pb' succeeded.
exit /b 0

:rename_server_env
set "ENV_SRC=%~dp0server\.env.example"
set "ENV_DST=%~dp0server\.env.local"

if not exist "!ENV_SRC!" (
    set "ENV_SRC=.\server\.env.example"
    set "ENV_DST=.\server\.env.local"
)

if exist "!ENV_DST!" (
    echo [SKIP] .\server\.env.local already exists. Skipping copy.
    exit /b 0
)

if not exist "!ENV_SRC!" (
    echo [ERROR] .\server\.env.example not found.
    exit /b 1
)

copy /y "!ENV_SRC!" "!ENV_DST!" >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Failed to copy .\server\.env.example to .\server\.env.local.
    exit /b 1
)

echo [OK] Copied .\server\.env.example to .\server\.env.local ^(kept original file^).
exit /b 0

:run_install_all
set "ROOT_DIR=%~dp0"
if not exist "!ROOT_DIR!package.json" set "ROOT_DIR=.\"

if exist "!ROOT_DIR!node_modules" if exist "!ROOT_DIR!server\node_modules" (
    echo [SKIP] Dependencies appear already installed ^(node_modules found^). Skipping 'npm run install:all'.
    exit /b 0
)

where npm >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'npm' command not found in PATH.
    exit /b 1
)

pushd "!ROOT_DIR!" >nul 2>&1
echo [PROCESS] Running 'npm run install:all'...
call npm run install:all
set "ERR=%errorlevel%"
popd >nul 2>&1

if not "%ERR%"=="0" (
    echo [ERROR] 'npm run install:all' failed with exit code %ERR%.
    exit /b 1
)

echo [OK] 'npm run install:all' completed successfully.
exit /b 0

:run_dev_all
set "ROOT_DIR=%~dp0"
if not exist "!ROOT_DIR!package.json" set "ROOT_DIR=.\"

where npm >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'npm' command not found in PATH.
    exit /b 1
)

pushd "!ROOT_DIR!" >nul 2>&1
echo [PROCESS] Executing 'npm run dev:all'...
call npm run dev:all
set "ERR=%errorlevel%"
popd >nul 2>&1

if not "%ERR%"=="0" (
    echo [ERROR] 'npm run dev:all' exited with code %ERR%.
    exit /b 1
)

exit /b 0

:refresh_path
for /f "tokens=2*" %%A in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul') do set "SYS_PATH=%%B"
for /f "tokens=2*" %%A in ('reg query "HKCU\Environment" /v Path 2^>nul') do set "USR_PATH=%%B"
set "PATH=!SYS_PATH!;!USR_PATH!;%ProgramFiles%\nodejs;%PATH%"
if exist "%ProgramFiles%\PostgreSQL" (
    for /d %%D in ("%ProgramFiles%\PostgreSQL\*") do (
        if exist "%%D\bin\psql.exe" set "PATH=%%D\bin;%PATH%"
    )
)
exit /b 0

:detect_pg
set "PG_FOUND=0"
where psql >nul 2>&1
if %errorlevel% equ 0 (
    set "PG_FOUND=1"
    for /f "delims=" %%p in ('psql -V 2^>nul') do echo [OK] PostgreSQL CLI detected: %%p
)

if exist "%ProgramFiles%\PostgreSQL" (
    for /d %%D in ("%ProgramFiles%\PostgreSQL\*") do (
        if exist "%%D\bin\psql.exe" (
            set "PATH=%%D\bin;%PATH%"
            if "!PG_FOUND!"=="0" (
                set "PG_FOUND=1"
                for /f "delims=" %%p in ('psql -V 2^>nul') do echo [OK] PostgreSQL found in %%D\bin: %%p
            )
        )
    )
)
exit /b 0

:ensure_pg_service
set "PG_SVC="
for /f "tokens=1" %%S in ('sc query state^= all 2^>nul ^| findstr /i "SERVICE_NAME:"') do (
    echo %%S | findstr /i "postgresql" >nul 2>&1
    if !errorlevel! equ 0 (
        for /f "tokens=2 delims=:" %%N in ("%%S") do (
            set "PG_SVC=%%N"
            set "PG_SVC=!PG_SVC: =!"
        )
    )
)

if defined PG_SVC (
    sc query "!PG_SVC!" | findstr /i "RUNNING" >nul 2>&1
    if !errorlevel! equ 0 (
        echo [OK] PostgreSQL service ^(!PG_SVC!^) is running.
    ) else (
        echo [INFO] Starting PostgreSQL service ^(!PG_SVC!^)...
        net start "!PG_SVC!" >nul 2>&1
        if !errorlevel! equ 0 (
            echo [OK] Started service !PG_SVC!.
        ) else (
            echo [WARNING] Failed to start service !PG_SVC!. Run as Administrator if needed.
        )
    )
)
exit /b 0

:ensure_existing_pg_db
set "PGPASSWORD=postgres"
set "PGHOST=127.0.0.1"
set "PGPORT=5432"
set "PGUSER=postgres"

psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "SELECT 1;" >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Cannot connect to PostgreSQL on 127.0.0.1:5432 as 'postgres' ^(check service or password 'postgres'^).
    set "PGPASSWORD="
    exit /b 1
)

set "DB_EXISTS="
for /f "tokens=* delims= " %%A in ('psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='pb';" 2^>nul') do set "DB_EXISTS=%%A"

if not "!DB_EXISTS!"=="1" (
    echo [INFO] Database 'pb' does not exist. Creating database 'pb'...
    psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "CREATE DATABASE pb;" >nul 2>&1
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to create database 'pb'.
        set "PGPASSWORD="
        exit /b 1
    )
    echo [OK] Database 'pb' created.
    call :import_sql_files
    set "IMP_ERR=%errorlevel%"
    set "PGPASSWORD="
    exit /b !IMP_ERR!
)

echo [OK] Database 'pb' already exists. Checking if SQL schema is already imported...
set "TABLE_COUNT=0"
for /f "tokens=* delims= " %%T in ('psql -h 127.0.0.1 -p 5432 -U postgres -d pb -tAc "SELECT count(*) FROM information_schema.tables WHERE table_schema='public';" 2^>nul') do set "TABLE_COUNT=%%T"

if "!TABLE_COUNT!"=="" set "TABLE_COUNT=0"

if !TABLE_COUNT! gtr 0 (
    echo [SKIP] Database 'pb' already has !TABLE_COUNT! public table^(s^). Skipping SQL import to protect existing data.
    set "PGPASSWORD="
    exit /b 0
)

echo [INFO] Database 'pb' is empty ^(0 public tables^). Importing SQL files...
call :import_sql_files
set "IMP_ERR=%errorlevel%"
set "PGPASSWORD="
exit /b !IMP_ERR!

:import_sql_files
set "SQL_FILES=001_init_0.0.3.sql 002_server_gateway.sql 003_server_name_category.sql"

for %%F in (%SQL_FILES%) do (
    set "SQL_PATH=%~dp0db\init\%%F"
    if not exist "!SQL_PATH!" (
        set "SQL_PATH=.\db\init\%%F"
    )

    if not exist "!SQL_PATH!" (
        echo [ERROR] SQL file not found: %%F ^(check .\db\init\^)
        exit /b 1
    )

    echo [PROCESS] Importing %%F into database 'pb'...
    psql -h 127.0.0.1 -p 5432 -U postgres -d pb -v ON_ERROR_STOP=1 -f "!SQL_PATH!"
    if %errorlevel% neq 0 (
        echo [ERROR] Failed while importing %%F.
        exit /b 1
    )
    echo [OK] Imported %%F successfully.
)

exit /b 0

:configure_and_import_pg
set "PGPASSWORD=postgres"
set "PGHOST=127.0.0.1"
set "PGPORT=5432"
set "PGUSER=postgres"

set /a RETRY=0
:wait_pg
psql -U postgres -d postgres -c "SELECT 1;" >nul 2>&1
if %errorlevel% equ 0 goto :pg_conn_ok
set /a RETRY+=1
if !RETRY! gtr 15 (
    echo [ERROR] PostgreSQL did not respond in time.
    exit /b 1
)
timeout /t 2 /nobreak >nul
goto :wait_pg

:pg_conn_ok
psql -U postgres -d postgres -c "ALTER USER postgres WITH PASSWORD 'postgres';" >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Failed to set password for user 'postgres'.
    exit /b 1
)
echo [OK] Password for user 'postgres' configured.

set "DB_EXISTS="
for /f "tokens=* delims= " %%A in ('psql -U postgres -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='pb';" 2^>nul') do set "DB_EXISTS=%%A"

if "!DB_EXISTS!"=="1" (
    echo [INFO] Database 'pb' already exists.
) else (
    psql -U postgres -d postgres -c "CREATE DATABASE pb;" >nul 2>&1
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to create database 'pb'.
        exit /b 1
    )
    echo [OK] Database 'pb' created.
)

call :import_sql_files
set "IMP_ERR=%errorlevel%"
set "PGPASSWORD="
exit /b !IMP_ERR!