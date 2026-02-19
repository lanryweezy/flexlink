@echo off
echo.
echo ==========================================
echo    Flexlink Local Testing - Step by Step
echo ==========================================
echo.

echo Step 1: Install Backend Dependencies
cd backend
pip install fastapi uvicorn python-dotenv sqlalchemy requests python-jose[cryptography] passlib[bcrypt] python-multipart
cd ..

echo.
echo Step 2: Install Frontend Dependencies
npm install

echo.
echo Step 3: Starting Backend Server...
echo Backend will be available at: http://localhost:8000
echo API documentation at: http://localhost:8000/docs
echo.
start "Flexlink Backend" cmd /k "cd backend && python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000"

echo Waiting for backend to start...
timeout /t 5 /nobreak > nul

echo.
echo Step 4: Starting Frontend Server...
echo Frontend will be available at: http://localhost:3000
echo.
start "Flexlink Frontend" cmd /k "npm run dev"

echo.
echo Step 5: Opening browsers...
timeout /t 5 /nobreak > nul
start http://localhost:3000
start http://localhost:8000/docs

echo.
echo ==========================================
echo   Local Testing Setup Complete!
echo ==========================================
echo.
echo Frontend: http://localhost:3000
echo Backend API: http://localhost:8000
echo API Docs: http://localhost:8000/docs
echo.
echo To test Flutter mobile app:
echo 1. Open a new terminal
echo 2. Run: flutter pub get
echo 3. Run: flutter run
echo.
echo Press any key to exit...
pause > nul