# Local Testing Script for Flexlink Apps
# This PowerShell script will help you test both Flutter and React apps locally

param(
    [string]$Mode = "all",  # Options: "flutter", "react", "backend", "all"
    [switch]$SkipDeps = $false,
    [switch]$Verbose = $false
)

$ErrorActionPreference = "Stop"

# Colors for output
$Green = @{ ForegroundColor = "Green" }
$Red = @{ ForegroundColor = "Red" }
$Yellow = @{ ForegroundColor = "Yellow" }
$Blue = @{ ForegroundColor = "Blue" }

function Write-Header {
    param([string]$Message)
    Write-Host "`n================================" @Blue
    Write-Host $Message @Blue
    Write-Host "================================`n" @Blue
}

function Write-Success {
    param([string]$Message)
    Write-Host "✅ $Message" @Green
}

function Write-Error {
    param([string]$Message)
    Write-Host "❌ $Message" @Red
}

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠️ $Message" @Yellow
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ️ $Message" @Blue
}

function Test-Command {
    param([string]$Command, [string]$Name)
    
    if (Get-Command $Command -ErrorAction SilentlyContinue) {
        Write-Success "$Name is installed"
        return $true
    } else {
        Write-Error "$Name is not installed"
        return $false
    }
}

function Check-Prerequisites {
    Write-Header "Checking Prerequisites"
    
    $allGood = $true
    
    # Check Node.js
    if (Test-Command "node" "Node.js") {
        $nodeVersion = node --version
        Write-Info "Node.js version: $nodeVersion"
    } else {
        $allGood = $false
        Write-Warning "Please install Node.js from https://nodejs.org/"
    }
    
    # Check npm
    if (Test-Command "npm" "npm") {
        $npmVersion = npm --version
        Write-Info "npm version: $npmVersion"
    } else {
        $allGood = $false
    }
    
    # Check Python
    if (Test-Command "python" "Python") {
        $pythonVersion = python --version
        Write-Info "Python version: $pythonVersion"
    } else {
        $allGood = $false
        Write-Warning "Please install Python 3.8+ from https://python.org/"
    }
    
    # Check Flutter
    if (Test-Command "flutter" "Flutter") {
        $flutterVersion = flutter --version | Select-String "Flutter"
        Write-Info "Flutter version: $flutterVersion"
        
        # Run Flutter Doctor
        Write-Info "Running Flutter Doctor..."
        flutter doctor --android-licenses 2>$null
        flutter doctor
    } else {
        $allGood = $false
        Write-Warning "Flutter not found. Installing Flutter..."
        Install-Flutter
    }
    
    return $allGood
}

function Install-Flutter {
    Write-Header "Installing Flutter"
    
    $flutterPath = "$env:USERPROFILE\flutter"
    
    if (Test-Path $flutterPath) {
        Write-Info "Flutter directory already exists at $flutterPath"
        $env:PATH += ";$flutterPath\bin"
        return
    }
    
    Write-Info "Downloading Flutter SDK..."
    
    $flutterZip = "$env:TEMP\flutter_windows.zip"
    $downloadUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip"
    
    try {
        Invoke-WebRequest -Uri $downloadUrl -OutFile $flutterZip -UseBasicParsing
        Write-Success "Flutter SDK downloaded"
        
        Write-Info "Extracting Flutter SDK..."
        Expand-Archive -Path $flutterZip -DestinationPath $env:USERPROFILE -Force
        
        # Add Flutter to PATH for this session
        $env:PATH += ";$flutterPath\bin"
        
        Write-Success "Flutter installed successfully"
        
        # Run flutter doctor
        flutter doctor
        
        # Clean up
        Remove-Item $flutterZip -Force
        
    } catch {
        Write-Error "Failed to install Flutter: $_"
        return $false
    }
}

function Setup-Environment {
    Write-Header "Setting up Environment"
    
    # Create .env.local if it doesn't exist
    $envLocal = ".env.local"
    if (-not (Test-Path $envLocal)) {
        Write-Info "Creating .env.local file..."
        @"
# Local Development Environment
ENVIRONMENT=development
VITE_API_URL=http://localhost:8000
VITE_FRONTEND_URL=http://localhost:3000

# API Keys (Add your keys here)
VITE_PAYSTACK_PUBLIC_KEY=pk_test_your_test_key_here
VITE_MONO_PUBLIC_KEY=test_pk_your_mono_test_key_here
GEMINI_API_KEY=your_gemini_api_key_here

# Feature Flags
VITE_ENABLE_AI_FEATURES=true
VITE_ENABLE_MOCK_PAYMENTS=true
VITE_DEBUG_MODE=true
"@ | Out-File -FilePath $envLocal -Encoding UTF8
        
        Write-Success ".env.local created"
        Write-Warning "Please add your actual API keys to .env.local"
    }
    
    # Create backend .env file
    $backendEnv = "backend\.env"
    if (-not (Test-Path $backendEnv)) {
        Write-Info "Creating backend .env file..."
        @"
# Backend Development Environment
ENVIRONMENT=development
DEBUG=true

# Database (using SQLite for local development)
DATABASE_URL=sqlite:///./flexlink_dev.db

# API Keys (Add your keys here)
PAYSTACK_SECRET_KEY=sk_test_your_test_key_here
MONO_SECRET_KEY=test_sk_your_mono_test_key_here
GEMINI_API_KEY=your_gemini_api_key_here

# Security
SECRET_KEY=dev_secret_key_not_for_production
ENCRYPTION_KEY=dev_encryption_key_32_bytes_long

# Feature Flags
USE_MOCK_BILLERS=true
ENABLE_AI_FEATURES=true
"@ | Out-File -FilePath $backendEnv -Encoding UTF8
        
        Write-Success "Backend .env created"
    }
}

function Install-Dependencies {
    if ($SkipDeps) {
        Write-Info "Skipping dependency installation"
        return
    }
    
    Write-Header "Installing Dependencies"
    
    # Install React dependencies
    if (Test-Path "package.json") {
        Write-Info "Installing React/Node dependencies..."
        npm install
        Write-Success "React dependencies installed"
    }
    
    # Install Flutter dependencies
    if (Test-Path "pubspec.yaml") {
        Write-Info "Installing Flutter dependencies..."
        flutter pub get
        Write-Success "Flutter dependencies installed"
    }
    
    # Install Python dependencies
    if (Test-Path "backend\requirements.txt") {
        Write-Info "Installing Python dependencies..."
        
        # Create virtual environment if it doesn't exist
        if (-not (Test-Path "backend\venv")) {
            Write-Info "Creating Python virtual environment..."
            Set-Location backend
            python -m venv venv
            Set-Location ..
        }
        
        # Activate virtual environment and install packages
        Set-Location backend
        & .\venv\Scripts\Activate.ps1
        pip install -r requirements.txt
        deactivate
        Set-Location ..
        
        Write-Success "Python dependencies installed"
    }
}

function Start-Backend {
    Write-Header "Starting Backend Server"
    
    if (-not (Test-Path "backend\main.py")) {
        Write-Error "Backend main.py not found"
        return $false
    }
    
    Write-Info "Starting FastAPI backend on http://localhost:8000"
    
    # Start backend in background
    $backendJob = Start-Job -ScriptBlock {
        Set-Location $args[0]
        Set-Location backend
        & .\venv\Scripts\Activate.ps1
        python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
    } -ArgumentList (Get-Location)
    
    # Wait for backend to start
    Write-Info "Waiting for backend to start..."
    $timeout = 30
    $elapsed = 0
    
    do {
        Start-Sleep 2
        $elapsed += 2
        
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:8000/health" -TimeoutSec 3 -UseBasicParsing
            if ($response.StatusCode -eq 200) {
                Write-Success "Backend is running at http://localhost:8000"
                Write-Info "API Documentation: http://localhost:8000/docs"
                return $backendJob
            }
        } catch {
            # Still starting up
        }
    } while ($elapsed -lt $timeout)
    
    Write-Error "Backend failed to start within $timeout seconds"
    Stop-Job $backendJob
    Remove-Job $backendJob
    return $null
}

function Start-React {
    Write-Header "Starting React Development Server"
    
    if (-not (Test-Path "package.json")) {
        Write-Error "package.json not found"
        return $false
    }
    
    Write-Info "Starting React app on http://localhost:3000"
    
    # Start React in background
    $reactJob = Start-Job -ScriptBlock {
        Set-Location $args[0]
        npm run dev -- --host 0.0.0.0 --port 3000
    } -ArgumentList (Get-Location)
    
    # Wait for React to start
    Write-Info "Waiting for React app to start..."
    $timeout = 30
    $elapsed = 0
    
    do {
        Start-Sleep 2
        $elapsed += 2
        
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:3000" -TimeoutSec 3 -UseBasicParsing
            if ($response.StatusCode -eq 200) {
                Write-Success "React app is running at http://localhost:3000"
                return $reactJob
            }
        } catch {
            # Still starting up
        }
    } while ($elapsed -lt $timeout)
    
    Write-Error "React app failed to start within $timeout seconds"
    Stop-Job $reactJob
    Remove-Job $reactJob
    return $null
}

function Start-Flutter {
    Write-Header "Starting Flutter Application"
    
    if (-not (Test-Path "pubspec.yaml")) {
        Write-Error "pubspec.yaml not found"
        return $false
    }
    
    Write-Info "Available Flutter devices:"
    flutter devices
    
    Write-Info "Starting Flutter app..."
    Write-Info "Choose your target:"
    Write-Info "1. Chrome (Web)"
    Write-Info "2. Windows (Desktop)"
    Write-Info "3. Android Emulator"
    Write-Info "4. iOS Simulator (macOS only)"
    
    $choice = Read-Host "Enter choice (1-4) or press Enter for Chrome"
    
    $device = "chrome"
    switch ($choice) {
        "1" { $device = "chrome" }
        "2" { $device = "windows" }
        "3" { $device = "android" }
        "4" { $device = "ios" }
        default { $device = "chrome" }
    }
    
    Write-Info "Starting Flutter on $device..."
    
    if ($device -eq "chrome") {
        # Start Flutter web
        $flutterJob = Start-Job -ScriptBlock {
            Set-Location $args[0]
            flutter run -d chrome --web-hostname 0.0.0.0 --web-port 8080
        } -ArgumentList (Get-Location)
        
        Start-Sleep 5
        Write-Success "Flutter web app should be starting at http://localhost:8080"
        return $flutterJob
    } else {
        # Start Flutter for other platforms
        flutter run -d $device
        return $null
    }
}

function Run-Tests {
    Write-Header "Running Tests"
    
    # Backend tests
    if (Test-Path "backend\tests") {
        Write-Info "Running backend tests..."
        Set-Location backend
        & .\venv\Scripts\Activate.ps1
        python -m pytest tests/ -v
        deactivate
        Set-Location ..
        Write-Success "Backend tests completed"
    }
    
    # Flutter tests
    if (Test-Path "test") {
        Write-Info "Running Flutter tests..."
        flutter test
        Write-Success "Flutter tests completed"
    }
    
    # React tests (if configured)
    if (Test-Path "package.json") {
        $packageContent = Get-Content "package.json" -Raw | ConvertFrom-Json
        if ($packageContent.scripts.test) {
            Write-Info "Running React tests..."
            npm test
            Write-Success "React tests completed"
        }
    }
}

function Show-URLs {
    Write-Header "Application URLs"
    
    Write-Success "🌐 React Web App: http://localhost:3000"
    Write-Success "📱 Flutter Web App: http://localhost:8080"
    Write-Success "🔧 Backend API: http://localhost:8000"
    Write-Success "📚 API Documentation: http://localhost:8000/docs"
    Write-Success "❤️ Health Check: http://localhost:8000/health"
    
    Write-Info "`nTo stop services:"
    Write-Info "- Press Ctrl+C in this window"
    Write-Info "- Or run: Get-Job | Stop-Job; Get-Job | Remove-Job"
}

function Cleanup {
    Write-Header "Cleaning up background jobs"
    
    Get-Job | Stop-Job
    Get-Job | Remove-Job
    
    Write-Success "All background jobs stopped"
}

# Main execution
try {
    Write-Header "🚀 Flexlink Local Testing Setup"
    
    # Check prerequisites
    if (-not (Check-Prerequisites)) {
        Write-Error "Prerequisites check failed. Please install missing requirements."
        exit 1
    }
    
    # Setup environment
    Setup-Environment
    
    # Install dependencies
    Install-Dependencies
    
    # Variables to track running services
    $backendJob = $null
    $reactJob = $null
    $flutterJob = $null
    
    # Start services based on mode
    switch ($Mode.ToLower()) {
        "backend" {
            $backendJob = Start-Backend
        }
        "react" {
            $backendJob = Start-Backend
            if ($backendJob) {
                Start-Sleep 3
                $reactJob = Start-React
            }
        }
        "flutter" {
            $backendJob = Start-Backend
            if ($backendJob) {
                Start-Sleep 3
                $flutterJob = Start-Flutter
            }
        }
        "all" {
            # Start backend first
            $backendJob = Start-Backend
            
            if ($backendJob) {
                Start-Sleep 3
                
                # Start React
                $reactJob = Start-React
                
                Start-Sleep 3
                
                # Start Flutter
                $flutterJob = Start-Flutter
            }
        }
        default {
            Write-Error "Invalid mode: $Mode. Use 'flutter', 'react', 'backend', or 'all'"
            exit 1
        }
    }
    
    # Show URLs
    Show-URLs
    
    # Run tests if requested
    if ($args -contains "--test") {
        Run-Tests
    }
    
    # Keep script running
    if ($backendJob -or $reactJob -or $flutterJob) {
        Write-Info "`nServices are running. Press Ctrl+C to stop all services."
        
        # Monitor jobs
        while ($true) {
            Start-Sleep 5
            
            # Check if any job failed
            $failedJobs = Get-Job | Where-Object { $_.State -eq "Failed" }
            if ($failedJobs) {
                Write-Warning "Some services have failed:"
                $failedJobs | ForEach-Object {
                    Write-Error "Job $($_.Name) failed"
                    Receive-Job $_ -Keep
                }
            }
        }
    }
    
} catch {
    Write-Error "Error occurred: $_"
    Cleanup
    exit 1
} finally {
    # Cleanup handler for Ctrl+C
    Register-EngineEvent PowerShell.Exiting -Action { Cleanup }
}