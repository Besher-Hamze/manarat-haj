@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"

if /i "%~1"=="--backend" goto start_backend
if /i "%~1"=="--ai" goto start_ai
if /i "%~1"=="--admin" goto start_admin

title منارة الحج والعمرة — تشغيل الكل
echo.
echo ============================================
echo   منارة الحج والعمرة — تشغيل محلي بدون Docker
echo ============================================
echo.

call :ensure_postgres
if errorlevel 1 (
  echo.
  echo PostgreSQL غير شغال على المنفذ 5432.
  echo ثبّت PostgreSQL محلياً وأنشئ:
  echo   المستخدم: manarat
  echo   كلمة المرور: manarat_secret
  echo   قاعدة البيانات: manarat
  echo   المنفذ: 5432
  echo.
  pause
  exit /b 1
)

if not exist "backend\uploads" mkdir "backend\uploads"

echo [1/3] تشغيل الخادم NestJS على http://localhost:3000
start "Manarat Backend" cmd /k ""%~f0" --backend"

echo [2/3] تشغيل المساعد الذكي على http://localhost:8000
start "Manarat AI" cmd /k ""%~f0" --ai"

echo [3/3] تشغيل لوحة الإدارة على http://localhost:5173
start "Manarat Admin" cmd /k ""%~f0" --admin"

echo.
echo انتظر بضع ثوان حتى تجهز الخدمات...
timeout /t 8 /nobreak >nul
start "" "http://localhost:5173"
start "" "http://localhost:3000/docs"

echo.
echo تم فتح نوافذ الخدمات.
echo   لوحة الإدارة:     http://localhost:5173
echo   واجهة البرمجة:    http://localhost:3000
echo   التوثيق:          http://localhost:3000/docs
echo   المساعد الذكي:    http://localhost:8000
echo.
echo حسابات التجربة — كلمة المرور للجميع: Admin@123
echo   مدير:  admin@manarat.com
echo   حاج:   user@manarat.com
echo   مكتب:  office@manarat.com
echo.
echo تطبيقات Flutter بعد جاهزية الخادم:
echo   user_app   ^> flutter run -d windows --dart-define=API_URL=http://localhost:3000/api
echo   office_app ^> flutter run -d windows --dart-define=API_URL=http://localhost:3000/api
echo.
pause
exit /b 0

:start_backend
title Manarat Backend
cd /d "%~dp0backend"
if not exist node_modules (
  echo تثبيت حزم الخادم...
  call npm install
)
echo تشغيل الخادم...
call npm run start:dev
pause
exit /b 0

:start_ai
title Manarat AI
cd /d "%~dp0ai-service"
if not exist ".venv\Scripts\python.exe" (
  echo إنشاء البيئة الافتراضية لبايثون...
  python -m venv .venv
)
call ".venv\Scripts\activate.bat"
python -c "import fastapi,langchain,chromadb,sentence_transformers" 2>nul
if errorlevel 1 (
  echo تثبيت مكتبات الذكاء الاصطناعي — قد يستغرق عدة دقائق في المرة الأولى...
  python -m pip install -r requirements.txt
)
echo تشغيل المساعد الذكي...
python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
pause
exit /b 0

:start_admin
title Manarat Admin
cd /d "%~dp0admin-dashboard"
if not exist node_modules (
  echo تثبيت حزم لوحة الإدارة...
  call npm install
)
echo تشغيل لوحة الإدارة...
call npm run dev
pause
exit /b 0

:ensure_postgres
echo جاري التحقق من PostgreSQL على localhost:5432 ...
for %%S in (postgresql-x64-18 postgresql-x64-17 postgresql-x64-16 postgresql-x64-15 postgresql-x64-14 postgresql-x64-13 PostgreSQL postgres) do (
  sc query "%%S" >nul 2>&1 && net start "%%S" >nul 2>&1
)

powershell -NoProfile -Command "try { $c = New-Object Net.Sockets.TcpClient; $c.Connect('127.0.0.1',5432); $c.Close(); exit 0 } catch { exit 1 }" >nul 2>&1
if errorlevel 1 exit /b 1

echo PostgreSQL يعمل.
where psql >nul 2>&1 || exit /b 0

set "PGPASSWORD=manarat_secret"
psql -h localhost -U manarat -d manarat -c "SELECT 1;" >nul 2>&1
if not errorlevel 1 exit /b 0

echo محاولة إنشاء المستخدم وقاعدة البيانات...
for %%P in (postgres postgres123 admin) do (
  set "PGPASSWORD=%%P"
  psql -h localhost -U postgres -d postgres -c "SELECT 1;" >nul 2>&1
  if not errorlevel 1 (
    psql -h localhost -U postgres -d postgres -c "DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='manarat') THEN CREATE ROLE manarat LOGIN PASSWORD 'manarat_secret'; END IF; END $$;"
    psql -h localhost -U postgres -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='manarat'" | findstr /c:"1" >nul
    if errorlevel 1 psql -h localhost -U postgres -d postgres -c "CREATE DATABASE manarat OWNER manarat;"
    psql -h localhost -U postgres -d postgres -c "GRANT ALL PRIVILEGES ON DATABASE manarat TO manarat;"
    exit /b 0
  )
)
exit /b 0
