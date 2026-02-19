import os
import requests
import json
import logging
from typing import Dict, Any, Optional
from datetime import datetime
import hashlib
import hmac
from fastapi import HTTPException

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class PaymentProviderError(Exception):
    """Custom exception for payment provider errors"""
    pass

class RealPaymentService:
    def __init__(self):
        # Environment-based configuration
        self.environment = os.getenv("PAYMENT_ENVIRONMENT", "test")  # test or live
        
        # Paystack Configuration
        self.paystack_secret_key = os.getenv("PAYSTACK_SECRET_KEY")
        self.paystack_public_key = os.getenv("PAYSTACK_PUBLIC_KEY")
        self.paystack_base_url = "https://api.paystack.co"
        
        # Flutterwave Configuration (backup)
        self.flutterwave_secret_key = os.getenv("FLUTTERWAVE_SECRET_KEY")
        self.flutterwave_public_key = os.getenv("FLUTTERWAVE_PUBLIC_KEY")
        self.flutterwave_base_url = "https://api.flutterwave.com/v3"
        
        # VTPass Configuration (for airtime/data)
        self.vtpass_username = os.getenv("VTPASS_USERNAME")
        self.vtpass_password = os.getenv("VTPASS_PASSWORD")
        self.vtpass_base_url = "https://vtpass.com/api"
        
        # IRecharge Configuration (alternative)
        self.irecharge_username = os.getenv("IRECHARGE_USERNAME")
        self.irecharge_password = os.getenv("IRECHARGE_PASSWORD")
        self.irecharge_base_url = "https://irecharge.com.ng/api"
        
        # Validate configuration
        self._validate_config()
    
    def _validate_config(self):
        """Validate that required environment variables are set"""
        required_vars = [
            "PAYSTACK_SECRET_KEY",
            "PAYSTACK_PUBLIC_KEY",
        ]
        
        missing_vars = [var for var in required_vars if not os.getenv(var)]
        if missing_vars:
            raise PaymentProviderError(f"Missing required environment variables: {missing_vars}")
    
    def _make_paystack_request(self, endpoint: str, method: str = "GET", data: Dict = None) -> Dict:
        """Make authenticated request to Paystack API"""
        url = f"{self.paystack_base_url}{endpoint}"
        headers = {
            "Authorization": f"Bearer {self.paystack_secret_key}",
            "Content-Type": "application/json"
        }
        
        try:
            if method.upper() == "GET":
                response = requests.get(url, headers=headers)
            elif method.upper() == "POST":
                response = requests.post(url, headers=headers, json=data)
            else:
                raise PaymentProviderError(f"Unsupported HTTP method: {method}")
            
            response.raise_for_status()
            return response.json()
            
        except requests.exceptions.RequestException as e:
            logger.error(f"Paystack API request failed: {str(e)}")
            raise PaymentProviderError(f"Payment provider request failed: {str(e)}")
    
    def _make_vtpass_request(self, endpoint: str, data: Dict) -> Dict:
        """Make authenticated request to VTPass API"""
        url = f"{self.vtpass_base_url}{endpoint}"
        headers = {
            "Content-Type": "application/json"
        }
        
        # Add authentication
        data.update({
            "username": self.vtpass_username,
            "password": self.vtpass_password
        })
        
        try:
            response = requests.post(url, headers=headers, json=data)
            response.raise_for_status()
            return response.json()
            
        except requests.exceptions.RequestException as e:
            logger.error(f"VTPass API request failed: {str(e)}")
            raise PaymentProviderError(f"VTPass request failed: {str(e)}")
    
    def buy_airtime(self, phone_number: str, amount: float, network: str) -> Dict[str, Any]:
        """Buy airtime using real payment provider"""
        try:
            # Validate inputs
            if not phone_number or not amount or not network:
                raise PaymentProviderError("Missing required parameters")
            
            # Normalize network name
            network_map = {
                "mtn": "MTN",
                "airtel": "AIRTEL",
                "glo": "GLO",
                "9mobile": "9MOBILE"
            }
            normalized_network = network_map.get(network.lower(), network.upper())
            
            # Use VTPass for airtime purchase
            vtpass_data = {
                "request_id": f"airtime_{datetime.now().strftime('%Y%m%d%H%M%S')}",
                "serviceID": f"{normalized_network.lower()}_VTU",
                "billersCode": phone_number,
                "variation_code": "001",  # Default variation
                "phone": phone_number,
                "amount": int(amount * 100),  # Convert to kobo
                "quantity": 1
            }
            
            logger.info(f"Purchasing airtime: {phone_number}, {amount}, {normalized_network}")
            
            # Make VTPass request
            response = self._make_vtpass_request("/pay", vtpass_data)
            
            # Process response
            if response.get("code") == "000":
                return {
                    "status": "success",
                    "message": "Airtime purchase successful",
                    "reference": response.get("requestId"),
                    "amount": amount,
                    "phone_number": phone_number,
                    "network": normalized_network,
                    "provider_response": response
                }
            else:
                raise PaymentProviderError(f"VTPass error: {response.get('response_description', 'Unknown error')}")
                
        except Exception as e:
            logger.error(f"Airtime purchase failed: {str(e)}")
            raise PaymentProviderError(f"Airtime purchase failed: {str(e)}")
    
    def buy_data(self, phone_number: str, amount: float, network: str, bundle: str) -> Dict[str, Any]:
        """Buy data bundle using real payment provider"""
        try:
            # Validate inputs
            if not phone_number or not amount or not network or not bundle:
                raise PaymentProviderError("Missing required parameters")
            
            # Normalize network name
            network_map = {
                "mtn": "MTN",
                "airtel": "AIRTEL",
                "glo": "GLO",
                "9mobile": "9MOBILE"
            }
            normalized_network = network_map.get(network.lower(), network.upper())
            
            # Map bundle sizes to VTPass codes
            bundle_map = {
                "1gb": "500",
                "2gb": "1000",
                "5gb": "2000",
                "10gb": "5000"
            }
            variation_code = bundle_map.get(bundle.lower(), "001")
            
            # Use VTPass for data purchase
            vtpass_data = {
                "request_id": f"data_{datetime.now().strftime('%Y%m%d%H%M%S')}",
                "serviceID": f"{normalized_network.lower()}_DATA",
                "billersCode": phone_number,
                "variation_code": variation_code,
                "phone": phone_number,
                "amount": int(amount * 100),  # Convert to kobo
                "quantity": 1
            }
            
            logger.info(f"Purchasing data: {phone_number}, {bundle}, {normalized_network}")
            
            # Make VTPass request
            response = self._make_vtpass_request("/pay", vtpass_data)
            
            # Process response
            if response.get("code") == "000":
                return {
                    "status": "success",
                    "message": "Data purchase successful",
                    "reference": response.get("requestId"),
                    "amount": amount,
                    "phone_number": phone_number,
                    "network": normalized_network,
                    "bundle": bundle,
                    "provider_response": response
                }
            else:
                raise PaymentProviderError(f"VTPass error: {response.get('response_description', 'Unknown error')}")
                
        except Exception as e:
            logger.error(f"Data purchase failed: {str(e)}")
            raise PaymentProviderError(f"Data purchase failed: {str(e)}")
    
    def pay_electricity(self, meter_number: str, amount: float, disco: str) -> Dict[str, Any]:
        """Pay electricity bill using real payment provider"""
        try:
            # Validate inputs
            if not meter_number or not amount or not disco:
                raise PaymentProviderError("Missing required parameters")
            
            # Normalize disco name
            disco_map = {
                "ikeja": "IKEJA",
                "eko": "EKO",
                "ibadan": "IBADAN",
                "enugu": "ENUGU",
                "jos": "JOS",
                "kaduna": "KADUNA",
                "kano": "KANO",
                "ph": "PH",
                "abuja": "ABUJA"
            }
            normalized_disco = disco_map.get(disco.lower(), disco.upper())
            
            # Use VTPass for electricity payment
            vtpass_data = {
                "request_id": f"electricity_{datetime.now().strftime('%Y%m%d%H%M%S')}",
                "serviceID": f"{normalized_disco.lower()}_POSTPAID",
                "billersCode": meter_number,
                "variation_code": "001",  # Default variation
                "phone": "",  # Not required for electricity
                "amount": int(amount * 100),  # Convert to kobo
                "quantity": 1
            }
            
            logger.info(f"Paying electricity: {meter_number}, {amount}, {normalized_disco}")
            
            # Make VTPass request
            response = self._make_vtpass_request("/pay", vtpass_data)
            
            # Process response
            if response.get("code") == "000":
                return {
                    "status": "success",
                    "message": "Electricity payment successful",
                    "reference": response.get("requestId"),
                    "amount": amount,
                    "meter_number": meter_number,
                    "disco": normalized_disco,
                    "provider_response": response
                }
            else:
                raise PaymentProviderError(f"VTPass error: {response.get('response_description', 'Unknown error')}")
                
        except Exception as e:
            logger.error(f"Electricity payment failed: {str(e)}")
            raise PaymentProviderError(f"Electricity payment failed: {str(e)}")
    
    def verify_transaction(self, reference: str) -> Dict[str, Any]:
        """Verify transaction status with payment provider"""
        try:
            # Try Paystack first
            response = self._make_paystack_request(f"/transaction/verify/{reference}")
            
            if response.get("status"):
                return {
                    "status": "success",
                    "verified": True,
                    "transaction_data": response.get("data", {}),
                    "provider": "paystack"
                }
            else:
                raise PaymentProviderError("Transaction verification failed")
                
        except Exception as e:
            logger.error(f"Transaction verification failed: {str(e)}")
            raise PaymentProviderError(f"Transaction verification failed: {str(e)}")
    
    def get_available_services(self) -> Dict[str, Any]:
        """Get available services from payment providers"""
        try:
            # Get VTPass services
            vtpass_data = {
                "username": self.vtpass_username,
                "password": self.vtpass_password
            }
            
            response = self._make_vtpass_request("/service-variations", vtpass_data)
            
            return {
                "status": "success",
                "services": response.get("content", {}),
                "provider": "vtpass"
            }
            
        except Exception as e:
            logger.error(f"Failed to get services: {str(e)}")
            raise PaymentProviderError(f"Failed to get services: {str(e)}")

# Global instance
payment_service = RealPaymentService() 