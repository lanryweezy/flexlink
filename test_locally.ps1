# Simplified Local Testing Script for Flexlink
# Run this script to test your app locally

Write-Host "🚀 Starting Flexlink Local Testing" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green

# Step 1: Check if we're in the right directory
$currentDir = Get-Location
Write-Host "📍 Current directory: $currentDir" -ForegroundColor Blue

# Step 2: Check prerequisites
Write-Host "`n🔍 Checking prerequisites..." -ForegroundColor Yellow

# Check Python
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✅ Python: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Python not found. Please install Python 3.8+" -ForegroundColor Red
    exit 1
}

# Check Node.js
try {
    $nodeVersion = node --version 2>&1
    Write-Host "✅ Node.js: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Node.js not found. Please install Node.js" -ForegroundColor Red
    exit 1
}

# Check Flutter
try {
    $flutterVersion = flutter --version 2>&1 | Select-String "Flutter"
    if ($flutterVersion) {
        Write-Host "✅ Flutter: $flutterVersion" -ForegroundColor Green
    } else {
        throw "Flutter not found"
    }
} catch {
    Write-Host "⚠️ Flutter not found. You can install it later for mobile testing" -ForegroundColor Yellow
}

# Step 3: Install Backend Dependencies
Write-Host "`n📦 Installing Backend Dependencies..." -ForegroundColor Yellow
try {
    pip install fastapi uvicorn sqlalchemy python-dotenv requests python-jose[cryptography] passlib[bcrypt] python-multipart
    Write-Host "✅ Backend dependencies installed" -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to install backend dependencies" -ForegroundColor Red
}

# Step 4: Install Frontend Dependencies
Write-Host "`n📦 Installing Frontend Dependencies..." -ForegroundColor Yellow
try {
    npm install
    Write-Host "✅ Frontend dependencies installed" -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to install frontend dependencies" -ForegroundColor Red
}

# Step 5: Start Backend Server
Write-Host "`n🖥️ Starting Backend Server..." -ForegroundColor Yellow
Write-Host "Backend will be available at: http://localhost:8000" -ForegroundColor Cyan
Write-Host "API docs will be available at: http://localhost:8000/docs" -ForegroundColor Cyan

Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$currentDir\backend'; python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000"

# Wait a moment for backend to start
Start-Sleep -Seconds 3

# Step 6: Start Frontend Server
Write-Host "`n🌐 Starting Frontend Server..." -ForegroundColor Yellow
Write-Host "Frontend will be available at: http://localhost:3000" -ForegroundColor Cyan

Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$currentDir'; npm run dev"

# Step 7: Test API Endpoints
Write-Host "`n🧪 Testing API Endpoints..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

try {
    $healthCheck = Invoke-RestMethod -Uri "http://localhost:8000/health" -Method Get -TimeoutSec 10
    Write-Host "✅ Backend health check passed" -ForegroundColor Green
} catch {
    Write-Host "⚠️ Backend health check failed - backend might still be starting" -ForegroundColor Yellow
}

# Step 8: Open Browser
Write-Host "`n🌐 Opening applications in browser..." -ForegroundColor Yellow
Start-Sleep -Seconds 2

# Open frontend
Start-Process "http://localhost:3000"

# Open API docs
Start-Process "http://localhost:8000/docs"

Write-Host "`n✨ Local testing setup complete!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host "🌐 Frontend: http://localhost:3000" -ForegroundColor Cyan
Write-Host "🔧 Backend API: http://localhost:8000" -ForegroundColor Cyan
Write-Host "📚 API Documentation: http://localhost:8000/docs" -ForegroundColor Cyan
Write-Host "`n📱 To test Flutter mobile app, run:" -ForegroundColor Yellow
Write-Host "   flutter run" -ForegroundColor White
Write-Host "`n🛑 To stop servers, close the PowerShell windows or press Ctrl+C" -ForegroundColor Yellow

# Step 9: Optional - Flutter setup
$flutterChoice = Read-Host "`n🤔 Do you want to test the Flutter mobile app now? (y/n)"
if ($flutterChoice -eq "y" -or $flutterChoice -eq "Y") {
    Write-Host "`n📱 Setting up Flutter..." -ForegroundColor Yellow
    
    try {
        # Get Flutter dependencies
        flutter pub get
        Write-Host "✅ Flutter dependencies installed" -ForegroundColor Green
        
        # Run Flutter doctor to check setup
        flutter doctor
        
        Write-Host "`n🚀 Starting Flutter app..." -ForegroundColor Yellow
        Write-Host "Choose your device when prompted" -ForegroundColor Cyan
        
        # Start Flutter app
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$currentDir'; flutter run"
        
    } catch {
        Write-Host "❌ Flutter setup failed. Make sure Flutter is properly installed" -ForegroundColor Red
        Write-Host "Run 'flutter doctor' to check your Flutter installation" -ForegroundColor Yellow
    }
}

Write-Host "`n🎉 Happy testing!" -ForegroundColor Green