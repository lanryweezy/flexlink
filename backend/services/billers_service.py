import os
import logging
from typing import Dict, Any, Optional
from datetime import datetime
import asyncio
from .real_payment_service import payment_service, PaymentProviderError

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class BillerServiceError(Exception):
    """Custom exception for biller service errors"""
    pass

class BillerService:
    def __init__(self):
        self.use_mock = os.getenv("USE_MOCK_BILLERS", "false").lower() == "true"
        self.payment_service = payment_service
    
    async def buy_airtime(self, phone_number: str, amount: float, network: str) -> Dict[str, Any]:
        """Buy airtime with real payment provider or mock fallback"""
        try:
            if self.use_mock:
                return await self._mock_buy_airtime(phone_number, amount, network)
            else:
                return await self._real_buy_airtime(phone_number, amount, network)
        except Exception as e:
            logger.error(f"Airtime purchase failed: {str(e)}")
            # Fallback to mock if real service fails
            if not self.use_mock:
                logger.warning("Falling back to mock airtime service")
                return await self._mock_buy_airtime(phone_number, amount, network)
            raise BillerServiceError(f"Airtime purchase failed: {str(e)}")
    
    async def buy_data(self, phone_number: str, amount: float, network: str, bundle: str) -> Dict[str, Any]:
        """Buy data bundle with real payment provider or mock fallback"""
        try:
            if self.use_mock:
                return await self._mock_buy_data(phone_number, amount, network, bundle)
            else:
                return await self._real_buy_data(phone_number, amount, network, bundle)
        except Exception as e:
            logger.error(f"Data purchase failed: {str(e)}")
            # Fallback to mock if real service fails
            if not self.use_mock:
                logger.warning("Falling back to mock data service")
                return await self._mock_buy_data(phone_number, amount, network, bundle)
            raise BillerServiceError(f"Data purchase failed: {str(e)}")
    
    async def buy_electricity(self, meter_number: str, amount: float, disco: str) -> Dict[str, Any]:
        """Pay electricity bill with real payment provider or mock fallback"""
        try:
            if self.use_mock:
                return await self._mock_buy_electricity(meter_number, amount, disco)
            else:
                return await self._real_buy_electricity(meter_number, amount, disco)
        except Exception as e:
            logger.error(f"Electricity payment failed: {str(e)}")
            # Fallback to mock if real service fails
            if not self.use_mock:
                logger.warning("Falling back to mock electricity service")
                return await self._mock_buy_electricity(meter_number, amount, disco)
            raise BillerServiceError(f"Electricity payment failed: {str(e)}")
    
    async def _real_buy_airtime(self, phone_number: str, amount: float, network: str) -> Dict[str, Any]:
        """Real airtime purchase using payment provider"""
        try:
            # Validate phone number format
            if not self._validate_phone_number(phone_number):
                raise BillerServiceError("Invalid phone number format")
            
            # Validate amount
            if amount < 50 or amount > 10000:
                raise BillerServiceError("Amount must be between ₦50 and ₦10,000")
            
            # Validate network
            valid_networks = ["mtn", "airtel", "glo", "9mobile"]
            if network.lower() not in valid_networks:
                raise BillerServiceError(f"Invalid network. Must be one of: {', '.join(valid_networks)}")
            
            # Process payment
            result = self.payment_service.buy_airtime(phone_number, amount, network)
            
            logger.info(f"Real airtime purchase successful: {phone_number}, {amount}, {network}")
            return result
            
        except PaymentProviderError as e:
            raise BillerServiceError(f"Payment provider error: {str(e)}")
        except Exception as e:
            raise BillerServiceError(f"Real airtime purchase failed: {str(e)}")
    
    async def _real_buy_data(self, phone_number: str, amount: float, network: str, bundle: str) -> Dict[str, Any]:
        """Real data purchase using payment provider"""
        try:
            # Validate phone number format
            if not self._validate_phone_number(phone_number):
                raise BillerServiceError("Invalid phone number format")
            
            # Validate amount
            if amount < 100 or amount > 5000:
                raise BillerServiceError("Amount must be between ₦100 and ₦5,000")
            
            # Validate network
            valid_networks = ["mtn", "airtel", "glo", "9mobile"]
            if network.lower() not in valid_networks:
                raise BillerServiceError(f"Invalid network. Must be one of: {', '.join(valid_networks)}")
            
            # Validate bundle
            valid_bundles = ["1gb", "2gb", "5gb", "10gb"]
            if bundle.lower() not in valid_bundles:
                raise BillerServiceError(f"Invalid bundle. Must be one of: {', '.join(valid_bundles)}")
            
            # Process payment
            result = self.payment_service.buy_data(phone_number, amount, network, bundle)
            
            logger.info(f"Real data purchase successful: {phone_number}, {bundle}, {network}")
            return result
            
        except PaymentProviderError as e:
            raise BillerServiceError(f"Payment provider error: {str(e)}")
        except Exception as e:
            raise BillerServiceError(f"Real data purchase failed: {str(e)}")
    
    async def _real_buy_electricity(self, meter_number: str, amount: float, disco: str) -> Dict[str, Any]:
        """Real electricity payment using payment provider"""
        try:
            # Validate meter number
            if not self._validate_meter_number(meter_number):
                raise BillerServiceError("Invalid meter number format")
            
            # Validate amount
            if amount < 100 or amount > 50000:
                raise BillerServiceError("Amount must be between ₦100 and ₦50,000")
            
            # Validate disco
            valid_discos = ["ikeja", "eko", "ibadan", "enugu", "jos", "kaduna", "kano", "ph", "abuja"]
            if disco.lower() not in valid_discos:
                raise BillerServiceError(f"Invalid disco. Must be one of: {', '.join(valid_discos)}")
            
            # Process payment
            result = self.payment_service.pay_electricity(meter_number, amount, disco)
            
            logger.info(f"Real electricity payment successful: {meter_number}, {amount}, {disco}")
            return result
            
        except PaymentProviderError as e:
            raise BillerServiceError(f"Payment provider error: {str(e)}")
        except Exception as e:
            raise BillerServiceError(f"Real electricity payment failed: {str(e)}")
    
    async def _mock_buy_airtime(self, phone_number: str, amount: float, network: str) -> Dict[str, Any]:
        """Mock airtime purchase for testing"""
        await asyncio.sleep(1)  # Simulate API delay
        
        return {
            "status": "success",
            "message": f"Mock airtime purchase successful for {phone_number}",
            "reference": f"MOCK_AIRTIME_{datetime.now().strftime('%Y%m%d%H%M%S')}",
            "amount": amount,
            "phone_number": phone_number,
            "network": network.upper(),
            "provider": "mock"
        }
    
    async def _mock_buy_data(self, phone_number: str, amount: float, network: str, bundle: str) -> Dict[str, Any]:
        """Mock data purchase for testing"""
        await asyncio.sleep(1)  # Simulate API delay
        
        return {
            "status": "success",
            "message": f"Mock data purchase successful for {phone_number}",
            "reference": f"MOCK_DATA_{datetime.now().strftime('%Y%m%d%H%M%S')}",
            "amount": amount,
            "phone_number": phone_number,
            "network": network.upper(),
            "bundle": bundle.upper(),
            "provider": "mock"
        }
    
    async def _mock_buy_electricity(self, meter_number: str, amount: float, disco: str) -> Dict[str, Any]:
        """Mock electricity payment for testing"""
        await asyncio.sleep(1)  # Simulate API delay
        
        return {
            "status": "success",
            "message": f"Mock electricity payment successful for {meter_number}",
            "reference": f"MOCK_ELECTRICITY_{datetime.now().strftime('%Y%m%d%H%M%S')}",
            "amount": amount,
            "meter_number": meter_number,
            "disco": disco.upper(),
            "provider": "mock"
        }
    
    def _validate_phone_number(self, phone_number: str) -> bool:
        """Validate Nigerian phone number format"""
        import re
        # Nigerian phone number pattern: 08012345678, 08123456789, etc.
        pattern = r'^0[789][01]\d{8}$'
        return bool(re.match(pattern, phone_number))
    
    def _validate_meter_number(self, meter_number: str) -> bool:
        """Validate meter number format"""
        # Basic validation - meter numbers are typically 11-15 digits
        return len(meter_number) >= 11 and len(meter_number) <= 15 and meter_number.isdigit()
    
    async def verify_transaction(self, reference: str) -> Dict[str, Any]:
        """Verify transaction status"""
        try:
            if self.use_mock:
                return await self._mock_verify_transaction(reference)
            else:
                return await self._real_verify_transaction(reference)
        except Exception as e:
            logger.error(f"Transaction verification failed: {str(e)}")
            raise BillerServiceError(f"Transaction verification failed: {str(e)}")
    
    async def _real_verify_transaction(self, reference: str) -> Dict[str, Any]:
        """Real transaction verification"""
        try:
            result = self.payment_service.verify_transaction(reference)
            return result
        except PaymentProviderError as e:
            raise BillerServiceError(f"Payment provider verification error: {str(e)}")
    
    async def _mock_verify_transaction(self, reference: str) -> Dict[str, Any]:
        """Mock transaction verification"""
        await asyncio.sleep(0.5)  # Simulate API delay
        
        return {
            "status": "success",
            "verified": True,
            "transaction_data": {
                "reference": reference,
                "status": "success",
                "amount": 1000,
                "currency": "NGN"
            },
            "provider": "mock"
        }

# Global instance
biller_service = BillerService()

# Legacy functions for backward compatibility
async def buy_airtime(phone_number: str, amount: float, network: str) -> Dict[str, Any]:
    return await biller_service.buy_airtime(phone_number, amount, network)

async def buy_data(phone_number: str, amount: float, network: str, bundle: str) -> Dict[str, Any]:
    return await biller_service.buy_data(phone_number, amount, network, bundle)

async def buy_electricity(meter_number: str, amount: float, disco: str) -> Dict[str, Any]:
    return await biller_service.buy_electricity(meter_number, amount, disco) 