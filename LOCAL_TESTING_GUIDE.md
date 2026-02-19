# 🚀 Flexlink Local Testing Guide

This guide will help you test your Flexlink Nigerian fintech app locally on your Windows machine.

## 📋 Prerequisites

Make sure you have the following installed:
- ✅ **Python 3.8+** (You have Python 3.13.5 ✅)
- ✅ **Node.js and npm** 
- ⚠️ **Flutter SDK** (optional, for mobile testing)
- ✅ **Git**

## 🎯 Quick Start

### Option 1: Automated Setup (Recommended)
Run the automated batch file:
```batch
start_local_testing.bat
```

### Option 2: Manual Step-by-Step

#### 1. Backend API Testing

```powershell
# Install backend dependencies
cd backend
pip install fastapi uvicorn python-dotenv sqlalchemy requests python-jose[cryptography] passlib[bcrypt] python-multipart

# Start backend server
python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

**Backend will be available at:**
- 🌐 API: http://localhost:8000
- 📚 Documentation: http://localhost:8000/docs
- 🏥 Health Check: http://localhost:8000/health

#### 2. React Frontend Testing

```powershell
# Install frontend dependencies (in root directory)
npm install

# Start development server
npm run dev
```

**Frontend will be available at:**
- 🌐 Web App: http://localhost:3000

#### 3. Flutter Mobile Testing

```powershell
# Get Flutter dependencies
flutter pub get

# Check Flutter setup
flutter doctor

# Run on emulator/device
flutter run
```

## 🧪 Testing Features

### Backend API Endpoints
Test these endpoints in your browser or API client:

1. **Health Check**: `GET http://localhost:8000/health`
2. **Authentication**: `POST http://localhost:8000/api/v1/auth/login`
3. **Billers**: `GET http://localhost:8000/api/v1/billers/services`
4. **Bills**: `GET http://localhost:8000/api/v1/bills/`

### Frontend Features
Navigate through these pages:

1. **Landing Page**: http://localhost:3000
2. **Authentication**: Registration/Login forms
3. **Dashboard**: User dashboard after login
4. **Bills**: Bill payment interface
5. **Transactions**: Transaction history

### Mobile App Features
Test these on Flutter app:

1. **Splash Screen**: App startup
2. **Onboarding**: Welcome screens
3. **Authentication**: Login/Register
4. **Dashboard**: Main user interface
5. **Bill Payments**: Airtime, Data, Electricity
6. **Transaction History**: Past transactions

## 🔧 Environment Configuration

Your environment files are already configured:

### `.env.local` (Frontend)
```env
ENVIRONMENT=development
VITE_API_URL=http://localhost:8000
VITE_FRONTEND_URL=http://localhost:3000
VITE_ENABLE_MOCK_PAYMENTS=true
```

### `backend/.env` (Backend)
```env
ENVIRONMENT=development
DATABASE_URL=sqlite:///./flexlink_dev.db
USE_MOCK_BILLERS=true
```

## 📱 Mobile Testing Options

### 1. Android Emulator
```bash
# Start Android emulator
flutter emulators --launch <emulator_id>
flutter run
```

### 2. Physical Device
```bash
# Enable USB debugging on your Android device
flutter devices
flutter run
```

### 3. Web (Flutter Web)
```bash
flutter run -d chrome
```

## 🐛 Troubleshooting

### Backend Issues
- **Port 8000 already in use**: Kill existing process or change port
- **Module not found**: Run `pip install -r requirements.txt`
- **Database errors**: Delete `flexlink_dev.db` and restart

### Frontend Issues
- **Port 3000 already in use**: The server will prompt for a different port
- **Dependencies missing**: Run `npm install`
- **API connection failed**: Ensure backend is running on port 8000

### Flutter Issues
- **Flutter not found**: Install Flutter SDK and add to PATH
- **Gradle build failed**: Run `flutter clean` then `flutter pub get`
- **No devices**: Start Android emulator or connect physical device

## 🔍 API Testing with Postman/Thunder Client

Import these sample requests:

### Authentication
```http
POST http://localhost:8000/api/v1/auth/register
Content-Type: application/json

{
  "email": "test@example.com",
  "password": "password123",
  "full_name": "Test User"
}
```

### Get Services
```http
GET http://localhost:8000/api/v1/billers/services
Authorization: Bearer <your_jwt_token>
```

## 📊 Performance Testing

Monitor these metrics while testing:
- **Response times**: API calls should be < 200ms
- **Memory usage**: Check for memory leaks
- **Database queries**: Monitor query performance

## 🔐 Security Testing

Test these security features:
- ✅ JWT token authentication
- ✅ Input validation
- ✅ Rate limiting
- ✅ CORS configuration

## 📈 Next Steps

After local testing is successful:

1. **Unit Tests**: Run `python -m pytest backend/tests/`
2. **Integration Tests**: Test API endpoints
3. **E2E Tests**: Test complete user flows
4. **Performance Tests**: Load testing
5. **Security Tests**: Penetration testing

## 🎉 Success Indicators

Your local testing is successful when:

- ✅ Backend starts without errors
- ✅ Frontend loads and displays correctly
- ✅ API endpoints respond properly
- ✅ Flutter app builds and runs
- ✅ Authentication flow works
- ✅ Mock payments are processed
- ✅ Database operations succeed

## 📞 Support

If you encounter issues:
1. Check the console logs for errors
2. Verify all dependencies are installed
3. Ensure environment variables are set correctly
4. Check that ports 3000 and 8000 are available

Happy testing! 🚀