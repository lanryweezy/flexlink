#!/usr/bin/env python3
"""
Comprehensive API Integration Test Script for Flexlink Backend
Tests all endpoints with real and mock data to ensure proper functionality
"""

import asyncio
import json
import requests
import time
from datetime import datetime
from typing import Dict, Any, List
import logging

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class FlexlinkAPITester:
    def __init__(self, base_url: str = "http://localhost:8000"):
        self.base_url = base_url
        self.session = requests.Session()
        self.auth_token = None
        self.test_results = []
        
    def log_test(self, test_name: str, success: bool, message: str = "", data: Dict = None):
        """Log test results"""
        result = {
            "test": test_name,
            "success": success,
            "message": message,
            "timestamp": datetime.now().isoformat(),
            "data": data or {}
        }
        self.test_results.append(result)
        
        status = "✅ PASS" if success else "❌ FAIL"
        logger.info(f"{status} {test_name}: {message}")
        
        if data:
            logger.debug(f"Data: {json.dumps(data, indent=2)}")
    
    def test_health_check(self) -> bool:
        """Test health check endpoint"""
        try:
            response = self.session.get(f"{self.base_url}/health")
            if response.status_code == 200:
                data = response.json()
                self.log_test("Health Check", True, "Service is healthy", data)
                return True
            else:
                self.log_test("Health Check", False, f"Status code: {response.status_code}")
                return False
        except Exception as e:
            self.log_test("Health Check", False, f"Exception: {str(e)}")
            return False
    
    def test_root_endpoint(self) -> bool:
        """Test root endpoint"""
        try:
            response = self.session.get(f"{self.base_url}/")
            if response.status_code == 200:
                data = response.json()
                self.log_test("Root Endpoint", True, "API information retrieved", data)
                return True
            else:
                self.log_test("Root Endpoint", False, f"Status code: {response.status_code}")
                return False
        except Exception as e:
            self.log_test("Root Endpoint", False, f"Exception: {str(e)}")
            return False
    
    def test_user_registration(self) -> bool:
        """Test user registration"""
        try:
            user_data = {
                "email": f"test_{int(time.time())}@flexlink.com",
                "password": "TestPassword123!",
                "first_name": "Test",
                "last_name": "User",
                "phone_number": "08012345678"
            }
            
            response = self.session.post(f"{self.base_url}/api/v1/users/register", json=user_data)
            if response.status_code == 201:
                data = response.json()
                self.log_test("User Registration", True, "User registered successfully", data)
                return True
            else:
                self.log_test("User Registration", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("User Registration", False, f"Exception: {str(e)}")
            return False
    
    def test_user_login(self) -> bool:
        """Test user login"""
        try:
            login_data = {
                "email": "test@flexlink.com",  # Use existing test user
                "password": "TestPassword123!"
            }
            
            response = self.session.post(f"{self.base_url}/api/v1/users/login", json=login_data)
            if response.status_code == 200:
                data = response.json()
                self.auth_token = data.get("access_token")
                self.session.headers.update({"Authorization": f"Bearer {self.auth_token}"})
                self.log_test("User Login", True, "User logged in successfully", {"token": self.auth_token[:20] + "..."})
                return True
            else:
                self.log_test("User Login", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("User Login", False, f"Exception: {str(e)}")
            return False
    
    def test_buy_airtime(self) -> bool:
        """Test airtime purchase"""
        if not self.auth_token:
            self.log_test("Buy Airtime", False, "No auth token available")
            return False
        
        try:
            airtime_data = {
                "phone_number": "08012345678",
                "amount": 100.0,
                "network": "mtn"
            }
            
            response = self.session.post(f"{self.base_url}/api/v1/billers/buy-airtime", json=airtime_data)
            if response.status_code == 200:
                data = response.json()
                self.log_test("Buy Airtime", True, "Airtime purchase successful", data)
                return True
            else:
                self.log_test("Buy Airtime", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("Buy Airtime", False, f"Exception: {str(e)}")
            return False
    
    def test_buy_data(self) -> bool:
        """Test data purchase"""
        if not self.auth_token:
            self.log_test("Buy Data", False, "No auth token available")
            return False
        
        try:
            data_purchase = {
                "phone_number": "08012345678",
                "amount": 200.0,
                "network": "airtel",
                "bundle": "1gb"
            }
            
            response = self.session.post(f"{self.base_url}/api/v1/billers/buy-data", json=data_purchase)
            if response.status_code == 200:
                data = response.json()
                self.log_test("Buy Data", True, "Data purchase successful", data)
                return True
            else:
                self.log_test("Buy Data", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("Buy Data", False, f"Exception: {str(e)}")
            return False
    
    def test_pay_electricity(self) -> bool:
        """Test electricity payment"""
        if not self.auth_token:
            self.log_test("Pay Electricity", False, "No auth token available")
            return False
        
        try:
            electricity_data = {
                "meter_number": "12345678901",
                "amount": 500.0,
                "disco": "ikeja"
            }
            
            response = self.session.post(f"{self.base_url}/api/v1/billers/buy-electricity", json=electricity_data)
            if response.status_code == 200:
                data = response.json()
                self.log_test("Pay Electricity", True, "Electricity payment successful", data)
                return True
            else:
                self.log_test("Pay Electricity", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("Pay Electricity", False, f"Exception: {str(e)}")
            return False
    
    def test_get_transactions(self) -> bool:
        """Test getting transaction history"""
        if not self.auth_token:
            self.log_test("Get Transactions", False, "No auth token available")
            return False
        
        try:
            response = self.session.get(f"{self.base_url}/api/v1/billers/transactions")
            if response.status_code == 200:
                data = response.json()
                self.log_test("Get Transactions", True, f"Retrieved {len(data.get('transactions', []))} transactions", data)
                return True
            else:
                self.log_test("Get Transactions", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("Get Transactions", False, f"Exception: {str(e)}")
            return False
    
    def test_get_services(self) -> bool:
        """Test getting available services"""
        try:
            response = self.session.get(f"{self.base_url}/api/v1/billers/services")
            if response.status_code == 200:
                data = response.json()
                self.log_test("Get Services", True, "Services retrieved successfully", data)
                return True
            else:
                self.log_test("Get Services", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("Get Services", False, f"Exception: {str(e)}")
            return False
    
    def test_ai_chat(self) -> bool:
        """Test AI chat endpoint"""
        if not self.auth_token:
            self.log_test("AI Chat", False, "No auth token available")
            return False
        
        try:
            chat_data = {
                "message": "What is my account balance?",
                "context": {
                    "user_id": "test_user",
                    "session_id": "test_session"
                }
            }
            
            response = self.session.post(f"{self.base_url}/api/v1/ai/chat", json=chat_data)
            if response.status_code == 200:
                data = response.json()
                self.log_test("AI Chat", True, "AI response received", data)
                return True
            else:
                self.log_test("AI Chat", False, f"Status code: {response.status_code}, Response: {response.text}")
                return False
        except Exception as e:
            self.log_test("AI Chat", False, f"Exception: {str(e)}")
            return False
    
    def test_error_handling(self) -> bool:
        """Test error handling with invalid requests"""
        try:
            # Test invalid JSON
            response = self.session.post(
                f"{self.base_url}/api/v1/billers/buy-airtime",
                data="invalid json",
                headers={"Content-Type": "application/json"}
            )
            if response.status_code == 422:
                self.log_test("Error Handling - Invalid JSON", True, "Properly handled invalid JSON")
            else:
                self.log_test("Error Handling - Invalid JSON", False, f"Expected 422, got {response.status_code}")
            
            # Test missing required fields
            response = self.session.post(f"{self.base_url}/api/v1/billers/buy-airtime", json={})
            if response.status_code == 422:
                self.log_test("Error Handling - Missing Fields", True, "Properly handled missing fields")
            else:
                self.log_test("Error Handling - Missing Fields", False, f"Expected 422, got {response.status_code}")
            
            # Test unauthorized access
            self.session.headers.pop("Authorization", None)
            response = self.session.get(f"{self.base_url}/api/v1/billers/transactions")
            if response.status_code == 401:
                self.log_test("Error Handling - Unauthorized", True, "Properly handled unauthorized access")
            else:
                self.log_test("Error Handling - Unauthorized", False, f"Expected 401, got {response.status_code}")
            
            # Restore auth token
            if self.auth_token:
                self.session.headers.update({"Authorization": f"Bearer {self.auth_token}"})
            
            return True
        except Exception as e:
            self.log_test("Error Handling", False, f"Exception: {str(e)}")
            return False
    
    def test_rate_limiting(self) -> bool:
        """Test rate limiting"""
        try:
            # Make multiple rapid requests
            responses = []
            for i in range(15):  # Exceed rate limit
                response = self.session.get(f"{self.base_url}/health")
                responses.append(response.status_code)
                time.sleep(0.1)  # Small delay
            
            # Check if rate limiting kicked in
            if 429 in responses:
                self.log_test("Rate Limiting", True, "Rate limiting is working")
                return True
            else:
                self.log_test("Rate Limiting", False, "Rate limiting not detected")
                return False
        except Exception as e:
            self.log_test("Rate Limiting", False, f"Exception: {str(e)}")
            return False
    
    def run_all_tests(self) -> Dict[str, Any]:
        """Run all tests and return results"""
        logger.info("🚀 Starting Flexlink API Integration Tests")
        logger.info(f"Testing against: {self.base_url}")
        
        # Run tests in order
        tests = [
            ("Health Check", self.test_health_check),
            ("Root Endpoint", self.test_root_endpoint),
            ("User Registration", self.test_user_registration),
            ("User Login", self.test_user_login),
            ("Get Services", self.test_get_services),
            ("Buy Airtime", self.test_buy_airtime),
            ("Buy Data", self.test_buy_data),
            ("Pay Electricity", self.test_pay_electricity),
            ("Get Transactions", self.test_get_transactions),
            ("AI Chat", self.test_ai_chat),
            ("Error Handling", self.test_error_handling),
            ("Rate Limiting", self.test_rate_limiting),
        ]
        
        passed = 0
        total = len(tests)
        
        for test_name, test_func in tests:
            try:
                if test_func():
                    passed += 1
            except Exception as e:
                self.log_test(test_name, False, f"Test crashed: {str(e)}")
        
        # Generate summary
        summary = {
            "total_tests": total,
            "passed": passed,
            "failed": total - passed,
            "success_rate": (passed / total) * 100 if total > 0 else 0,
            "timestamp": datetime.now().isoformat(),
            "base_url": self.base_url,
            "results": self.test_results
        }
        
        logger.info("📊 Test Summary:")
        logger.info(f"Total Tests: {total}")
        logger.info(f"Passed: {passed}")
        logger.info(f"Failed: {total - passed}")
        logger.info(f"Success Rate: {summary['success_rate']:.1f}%")
        
        if passed == total:
            logger.info("🎉 All tests passed!")
        else:
            logger.warning("⚠️ Some tests failed. Check the results above.")
        
        return summary
    
    def save_results(self, filename: str = "test_results.json"):
        """Save test results to file"""
        summary = self.run_all_tests()
        
        with open(filename, 'w') as f:
            json.dump(summary, f, indent=2)
        
        logger.info(f"📄 Test results saved to {filename}")

def main():
    """Main function to run tests"""
    import argparse
    
    parser = argparse.ArgumentParser(description="Flexlink API Integration Tests")
    parser.add_argument("--url", default="http://localhost:8000", help="Base URL for API")
    parser.add_argument("--save", action="store_true", help="Save results to file")
    parser.add_argument("--output", default="test_results.json", help="Output file name")
    
    args = parser.parse_args()
    
    tester = FlexlinkAPITester(args.url)
    
    if args.save:
        tester.save_results(args.output)
    else:
        tester.run_all_tests()

if __name__ == "__main__":
    main() 