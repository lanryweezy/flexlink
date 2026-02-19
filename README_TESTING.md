# 🧪 Flexlink Local Testing Guide

This guide will help you test both the **Flutter mobile app** and **React web app** locally on Windows.

## 🚀 Quick Start

### Option 1: Use the Interactive Script (Recommended)
```cmd
quick_start.bat
```

### Option 2: Use PowerShell Script
```powershell
# Test everything
.\test_local_apps.ps1 -Mode all

# Test specific components
.\test_local_apps.ps1 -Mode react      # React web app only
.\test_local_apps.ps1 -Mode flutter    # Flutter mobile app only
.\test_local_apps.ps1 -Mode backend    # Backend API only
```

### Option 3: Manual Setup
See the [Manual Setup](#manual-setup) section below.

---

## 📋 Prerequisites

### Required Tools
- **Node.js 18+** - Download from [nodejs.org](https://nodejs.org)
- **Python 3.8+** - Download from [python.org](https://python.org)
- **Flutter SDK** - Will be installed automatically by our scripts
- **Git** - Download from [git-scm.com](https://git-scm.com)

### Optional Tools
- **Android Studio** - For Android mobile testing
- **Visual Studio Code** - Recommended editor with Flutter extension

---

## 🛠️ Flutter Setup

If Flutter is not installed, run:
```powershell
.\flutter_setup.ps1
```

Or install manually:
1. Download Flutter SDK from [flutter.dev](https://flutter.dev)
2. Extract to `C:\flutter`
3. Add `C:\flutter\bin` to your PATH
4. Run `flutter doctor` to verify installation

---

## 📱 Testing Applications

### 1. Backend API (FastAPI)
**Port: 8000**

```bash
# Start backend
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

**Test URLs:**
- Health: http://localhost:8000/health
- API Docs: http://localhost:8000/docs
- Root: http://localhost:8000

### 2. React Web App (Vite)
**Port: 3000**

```bash
# Start React app
npm install
npm run dev
```

**Test URL:** http://localhost:3000

### 3. Flutter Web App
**Port: 8080**

```bash
# Start Flutter web
flutter pub get
flutter run -d chrome --web-port 8080
```

**Test URL:** http://localhost:8080

### 4. Flutter Mobile App

```bash
# For Android emulator
flutter run -d android

# For Windows desktop
flutter run -d windows

# List available devices
flutter devices
```

---

## 🧪 Running Tests

### Quick Test
```bash
python test_simple.py
```

### Backend Tests
```bash
cd backend
pytest tests/ -v
```

### Flutter Tests
```bash
flutter test
```

### Integration Tests
```bash
python scripts/production_test_runner.py
```

---

## 🔧 Manual Setup

### 1. Environment Configuration

Create `.env.local` file in root:
```env
# Development Environment
ENVIRONMENT=development
VITE_API_URL=http://localhost:8000
VITE_FRONTEND_URL=http://localhost:3000

# API Keys (Add your test keys)
VITE_PAYSTACK_PUBLIC_KEY=pk_test_your_key_here
VITE_MONO_PUBLIC_KEY=test_pk_your_key_here
GEMINI_API_KEY=your_gemini_api_key_here

# Feature Flags
VITE_ENABLE_AI_FEATURES=true
VITE_ENABLE_MOCK_PAYMENTS=true
```

Create `backend/.env` file:
```env
# Backend Environment
ENVIRONMENT=development
DATABASE_URL=sqlite:///./flexlink_dev.db

# API Keys (Add your test keys)
PAYSTACK_SECRET_KEY=sk_test_your_key_here
MONO_SECRET_KEY=test_sk_your_key_here
GEMINI_API_KEY=your_gemini_api_key_here

# Security
SECRET_KEY=dev_secret_key_not_for_production
USE_MOCK_BILLERS=true
```

### 2. Install Dependencies

```bash
# Node.js dependencies
npm install

# Python dependencies
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
cd ..

# Flutter dependencies
flutter pub get
```

### 3. Start Services Manually

**Terminal 1 - Backend:**
```bash
cd backend
venv\Scripts\activate
uvicorn main:app --reload --port 8000
```

**Terminal 2 - React:**
```bash
npm run dev
```

**Terminal 3 - Flutter:**
```bash
flutter run -d chrome --web-port 8080
```

---

## 🐛 Troubleshooting

### Common Issues

**1. Flutter not found**
```bash
# Install Flutter
.\flutter_setup.ps1
# Or add Flutter to PATH manually
```

**2. Python module not found**
```bash
# Activate virtual environment
cd backend
venv\Scripts\activate
pip install -r requirements.txt
```

**3. Node modules missing**
```bash
# Clean install
rm -rf node_modules package-lock.json
npm install
```

**4. Port already in use**
```bash
# Kill processes on specific ports
netstat -ano | findstr :8000
taskkill /PID <PID> /F
```

**5. PowerShell execution policy**
```powershell
# Run as Administrator
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Flutter Doctor Issues

```bash
flutter doctor -v
```

Common fixes:
- Install Android Studio for Android development
- Install Visual Studio Build Tools for Windows development
- Accept Android licenses: `flutter doctor --android-licenses`

---

## 🌐 Application URLs

When all services are running:

| Service | URL | Description |
|---------|-----|-------------|
| React Web | http://localhost:3000 | Main web application |
| Flutter Web | http://localhost:8080 | Mobile web version |
| Backend API | http://localhost:8000 | REST API |
| API Documentation | http://localhost:8000/docs | Interactive API docs |
| Health Check | http://localhost:8000/health | Service health status |

---

## 📊 Testing Features

### Core Features to Test

**Authentication:**
- [ ] User registration
- [ ] User login
- [ ] JWT token handling

**AI Chat:**
- [ ] Send messages to AI
- [ ] Receive AI responses
- [ ] Financial action suggestions

**Payment Integration:**
- [ ] View biller services
- [ ] Simulate airtime purchase
- [ ] Mock data bundle purchase
- [ ] Test payment flows

**Bank Integration:**
- [ ] Mock account linking
- [ ] View account balances
- [ ] Transaction history

**Mobile Features (Flutter):**
- [ ] Responsive design
- [ ] Touch interactions
- [ ] Navigation between screens
- [ ] Dark/light mode

**Web Features (React):**
- [ ] Browser compatibility
- [ ] Responsive design
- [ ] Theme switching
- [ ] Animation performance

---

## 🚀 Next Steps

After local testing:

1. **Configure API Keys**: Add real API keys for Paystack, Mono, and Gemini
2. **Database Setup**: Configure PostgreSQL for production-like testing
3. **Mobile Testing**: Test on real Android/iOS devices
4. **Performance Testing**: Use browser dev tools and Flutter inspector
5. **Production Deployment**: Follow the production deployment guide

---

## 💡 Tips

- Use browser developer tools to debug React app
- Use Flutter Inspector for Flutter debugging
- Check backend logs in terminal for API issues
- Use Postman or similar tools to test API endpoints directly
- Monitor network requests in browser for API connectivity issues

---

**Happy Testing! 🎉**