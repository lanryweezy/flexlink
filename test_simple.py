#!/usr/bin/env python3
"""
Simple test script to verify Flexlink components are working locally
"""

import requests
import json
import time
import sys
import subprocess
import os
from pathlib import Path

def test_backend_health():
    """Test if backend is running and healthy"""
    print("🔍 Testing Backend Health...")
    
    try:
        response = requests.get("http://localhost:8000/health", timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Backend is healthy: {data.get('status')}")
            print(f"   Environment: {data.get('environment')}")
            print(f"   Version: {data.get('version')}")
            return True
        else:
            print(f"❌ Backend health check failed: {response.status_code}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ Cannot connect to backend: {e}")
        return False

def test_backend_api():
    """Test basic API endpoints"""
    print("\n🔍 Testing Backend API Endpoints...")
    
    endpoints = [
        ("/", "Root endpoint"),
        ("/api/v1/billers/services", "Biller services"),
        ("/docs", "API documentation"),
    ]
    
    success_count = 0
    
    for endpoint, description in endpoints:
        try:
            response = requests.get(f"http://localhost:8000{endpoint}", timeout=5)
            if response.status_code == 200:
                print(f"✅ {description}: OK")
                success_count += 1
            else:
                print(f"⚠️ {description}: {response.status_code}")
        except requests.exceptions.RequestException as e:
            print(f"❌ {description}: Connection failed")
    
    print(f"\nAPI Test Results: {success_count}/{len(endpoints)} endpoints working")
    return success_count > 0

def test_frontend_react():
    """Test if React frontend is accessible"""
    print("\n🔍 Testing React Frontend...")
    
    try:
        response = requests.get("http://localhost:3000", timeout=5)
        if response.status_code == 200:
            print("✅ React frontend is accessible")
            if "flexlink" in response.text.lower():
                print("✅ Flexlink content detected")
            else:
                print("⚠️ Flexlink content not detected in response")
            return True
        else:
            print(f"❌ React frontend returned: {response.status_code}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ Cannot connect to React frontend: {e}")
        print("   Make sure React dev server is running on port 3000")
        return False

def test_flutter_web():
    """Test if Flutter web app is accessible"""
    print("\n🔍 Testing Flutter Web App...")
    
    try:
        response = requests.get("http://localhost:8080", timeout=5)
        if response.status_code == 200:
            print("✅ Flutter web app is accessible")
            return True
        else:
            print(f"❌ Flutter web app returned: {response.status_code}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"❌ Cannot connect to Flutter web app: {e}")
        print("   Make sure Flutter is running on port 8080")
        return False

def check_dependencies():
    """Check if required tools are installed"""
    print("🔍 Checking Dependencies...")
    
    tools = [
        ("node", "Node.js"),
        ("npm", "npm"),
        ("python", "Python"),
        ("flutter", "Flutter"),
    ]
    
    missing = []
    
    for cmd, name in tools:
        try:
            result = subprocess.run([cmd, "--version"], 
                                  capture_output=True, text=True, timeout=5)
            if result.returncode == 0:
                version = result.stdout.strip().split('\n')[0]
                print(f"✅ {name}: {version}")
            else:
                print(f"❌ {name}: Command failed")
                missing.append(name)
        except (subprocess.TimeoutExpired, FileNotFoundError):
            print(f"❌ {name}: Not found")
            missing.append(name)
    
    if missing:
        print(f"\n⚠️ Missing tools: {', '.join(missing)}")
        print("Please install missing tools before running tests")
        return False
    
    return True

def check_project_files():
    """Check if required project files exist"""
    print("\n🔍 Checking Project Files...")
    
    files = [
        ("package.json", "React configuration"),
        ("pubspec.yaml", "Flutter configuration"),
        ("backend/main.py", "Backend main file"),
        ("backend/requirements.txt", "Python requirements"),
    ]
    
    missing = []
    
    for file_path, description in files:
        if Path(file_path).exists():
            print(f"✅ {description}: Found")
        else:
            print(f"❌ {description}: Missing ({file_path})")
            missing.append(file_path)
    
    if missing:
        print(f"\n⚠️ Missing files: {', '.join(missing)}")
        return False
    
    return True

def start_services_check():
    """Provide instructions for starting services"""
    print("\n📋 Service Startup Instructions:")
    print("=" * 50)
    
    print("\n1. Start Backend (Terminal 1):")
    print("   cd backend")
    print("   python -m venv venv")
    print("   venv\\Scripts\\activate  # On Windows")
    print("   pip install -r requirements.txt")
    print("   python -m uvicorn main:app --reload --port 8000")
    
    print("\n2. Start React Frontend (Terminal 2):")
    print("   npm install")
    print("   npm run dev")
    
    print("\n3. Start Flutter Web (Terminal 3):")
    print("   flutter pub get")
    print("   flutter run -d chrome --web-port 8080")
    
    print("\n4. Or use the PowerShell script:")
    print("   .\\test_local_apps.ps1 -Mode all")

def main():
    """Main test function"""
    print("🚀 Flexlink Local Testing")
    print("=" * 50)
    
    # Check dependencies first
    if not check_dependencies():
        print("\n❌ Dependencies check failed")
        return False
    
    # Check project files
    if not check_project_files():
        print("\n❌ Project files check failed")
        return False
    
    # Test services
    print("\n" + "=" * 50)
    print("Testing Running Services...")
    print("=" * 50)
    
    backend_ok = test_backend_health()
    if backend_ok:
        api_ok = test_backend_api()
    else:
        api_ok = False
    
    react_ok = test_frontend_react()
    flutter_ok = test_flutter_web()
    
    # Summary
    print("\n" + "=" * 50)
    print("TEST SUMMARY")
    print("=" * 50)
    
    results = [
        ("Backend Health", backend_ok),
        ("Backend API", api_ok),
        ("React Frontend", react_ok),
        ("Flutter Web", flutter_ok),
    ]
    
    total_tests = len(results)
    passed_tests = sum(1 for _, passed in results if passed)
    
    for test_name, passed in results:
        status = "✅ PASS" if passed else "❌ FAIL"
        print(f"{status} {test_name}")
    
    print(f"\nResults: {passed_tests}/{total_tests} tests passed")
    
    if passed_tests == 0:
        print("\n⚠️ No services are running.")
        start_services_check()
    elif passed_tests < total_tests:
        print(f"\n⚠️ Some services are not running properly.")
        print("Check the logs and ensure all services are started.")
    else:
        print("\n🎉 All tests passed! Flexlink is running perfectly!")
        print("\nApplication URLs:")
        print("📱 Flutter Web: http://localhost:8080")
        print("🌐 React Web:   http://localhost:3000")
        print("🔧 Backend API: http://localhost:8000")
        print("📚 API Docs:    http://localhost:8000/docs")
    
    return passed_tests == total_tests

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)