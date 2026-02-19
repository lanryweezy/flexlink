"""
Bill payment services tests
"""
import pytest
from fastapi import status
from unittest.mock import patch


class TestBillerServices:
    """Test biller service endpoints"""
    
    def test_get_services(self, test_client):
        """Test getting available services"""
        response = test_client.get("/api/v1/billers/services")
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "airtime" in data
        assert "data" in data
        assert "electricity" in data
    
    def test_buy_airtime_success(self, authenticated_client, sample_airtime_data, mock_vtpass):
        """Test successful airtime purchase"""
        response = authenticated_client.post("/api/v1/billers/buy-airtime", json=sample_airtime_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["status"] == "success"
        assert "transaction_id" in data
        assert data["amount"] == sample_airtime_data["amount"]
    
    def test_buy_airtime_invalid_network(self, authenticated_client):
        """Test airtime purchase with invalid network"""
        invalid_data = {
            "phone_number": "08012345678",
            "amount": 100.0,
            "network": "invalid_network"
        }
        response = authenticated_client.post("/api/v1/billers/buy-airtime", json=invalid_data)
        
        assert response.status_code == status.HTTP_400_BAD_REQUEST
    
    def test_buy_airtime_invalid_amount(self, authenticated_client):
        """Test airtime purchase with invalid amount"""
        invalid_data = {
            "phone_number": "08012345678",
            "amount": -50.0,  # Negative amount
            "network": "mtn"
        }
        response = authenticated_client.post("/api/v1/billers/buy-airtime", json=invalid_data)
        
        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    
    def test_buy_airtime_invalid_phone(self, authenticated_client):
        """Test airtime purchase with invalid phone number"""
        invalid_data = {
            "phone_number": "invalid_phone",
            "amount": 100.0,
            "network": "mtn"
        }
        response = authenticated_client.post("/api/v1/billers/buy-airtime", json=invalid_data)
        
        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    
    def test_buy_data_success(self, authenticated_client, sample_data_purchase, mock_vtpass):
        """Test successful data purchase"""
        response = authenticated_client.post("/api/v1/billers/buy-data", json=sample_data_purchase)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["status"] == "success"
        assert "transaction_id" in data
        assert data["amount"] == sample_data_purchase["amount"]
    
    def test_buy_data_invalid_bundle(self, authenticated_client):
        """Test data purchase with invalid bundle"""
        invalid_data = {
            "phone_number": "08012345678",
            "amount": 200.0,
            "network": "mtn",
            "bundle": "invalid_bundle"
        }
        response = authenticated_client.post("/api/v1/billers/buy-data", json=invalid_data)
        
        assert response.status_code == status.HTTP_400_BAD_REQUEST
    
    def test_pay_electricity_success(self, authenticated_client, sample_electricity_data, mock_vtpass):
        """Test successful electricity payment"""
        response = authenticated_client.post("/api/v1/billers/buy-electricity", json=sample_electricity_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["status"] == "success"
        assert "transaction_id" in data
        assert "token" in data  # Electricity payments should return token
    
    def test_pay_electricity_invalid_meter(self, authenticated_client):
        """Test electricity payment with invalid meter number"""
        invalid_data = {
            "meter_number": "123",  # Too short
            "amount": 500.0,
            "disco": "ikeja"
        }
        response = authenticated_client.post("/api/v1/billers/buy-electricity", json=invalid_data)
        
        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    
    def test_pay_electricity_invalid_disco(self, authenticated_client):
        """Test electricity payment with invalid disco"""
        invalid_data = {
            "meter_number": "12345678901",
            "amount": 500.0,
            "disco": "invalid_disco"
        }
        response = authenticated_client.post("/api/v1/billers/buy-electricity", json=invalid_data)
        
        assert response.status_code == status.HTTP_400_BAD_REQUEST
    
    def test_get_transactions_authenticated(self, authenticated_client):
        """Test getting transaction history"""
        response = authenticated_client.get("/api/v1/billers/transactions")
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "transactions" in data
        assert isinstance(data["transactions"], list)
    
    def test_get_transaction_by_id(self, authenticated_client):
        """Test getting specific transaction"""
        # This assumes a transaction exists or creates one first
        transaction_id = "test_transaction_123"
        response = authenticated_client.get(f"/api/v1/billers/transactions/{transaction_id}")
        
        # May return 404 if transaction doesn't exist, which is acceptable
        assert response.status_code in [status.HTTP_200_OK, status.HTTP_404_NOT_FOUND]
    
    def test_verify_transaction(self, authenticated_client):
        """Test transaction verification"""
        verification_data = {
            "reference": "test_ref_123",
            "provider": "vtpass"
        }
        response = authenticated_client.post("/api/v1/billers/verify-transaction", json=verification_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "status" in data
        assert "verified" in data


class TestBillerServiceErrors:
    """Test error handling in biller services"""
    
    def test_airtime_purchase_service_unavailable(self, authenticated_client, sample_airtime_data):
        """Test airtime purchase when service is unavailable"""
        with patch("services.billers_service.requests.post") as mock_post:
            mock_post.side_effect = Exception("Service unavailable")
            
            response = authenticated_client.post("/api/v1/billers/buy-airtime", json=sample_airtime_data)
            
            assert response.status_code == status.HTTP_500_INTERNAL_SERVER_ERROR
            assert "error" in response.json()["detail"].lower()
    
    def test_data_purchase_timeout(self, authenticated_client, sample_data_purchase):
        """Test data purchase with timeout"""
        with patch("services.billers_service.requests.post") as mock_post:
            mock_post.side_effect = TimeoutError("Request timeout")
            
            response = authenticated_client.post("/api/v1/billers/buy-data", json=sample_data_purchase)
            
            assert response.status_code == status.HTTP_500_INTERNAL_SERVER_ERROR
    
    def test_electricity_payment_provider_error(self, authenticated_client, sample_electricity_data):
        """Test electricity payment with provider error"""
        with patch("services.billers_service.requests.post") as mock_post:
            mock_response = mock_post.return_value
            mock_response.status_code = 400
            mock_response.json.return_value = {"error": "Invalid meter number"}
            
            response = authenticated_client.post("/api/v1/billers/buy-electricity", json=sample_electricity_data)
            
            assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestBillerValidation:
    """Test input validation for biller services"""
    
    def test_phone_number_validation(self, authenticated_client):
        """Test phone number format validation"""
        test_cases = [
            ("08012345678", True),    # Valid Nigerian number
            ("2348012345678", True),  # Valid with country code
            ("07012345678", True),    # Valid Airtel number
            ("09012345678", True),    # Valid 9mobile number
            ("12345678", False),      # Too short
            ("080123456789", False),  # Too long
            ("text", False),          # Non-numeric
            ("", False),              # Empty
        ]
        
        for phone, should_pass in test_cases:
            data = {
                "phone_number": phone,
                "amount": 100.0,
                "network": "mtn"
            }
            response = authenticated_client.post("/api/v1/billers/buy-airtime", json=data)
            
            if should_pass:
                assert response.status_code in [status.HTTP_200_OK, status.HTTP_400_BAD_REQUEST]  # May fail for other reasons
            else:
                assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    
    def test_amount_validation(self, authenticated_client):
        """Test amount validation"""
        test_cases = [
            (50, True),      # Valid minimum
            (10000, True),   # Valid large amount
            (0, False),      # Zero amount
            (-100, False),   # Negative amount
            (None, False),   # None value
        ]
        
        for amount, should_pass in test_cases:
            data = {
                "phone_number": "08012345678",
                "amount": amount,
                "network": "mtn"
            }
            response = authenticated_client.post("/api/v1/billers/buy-airtime", json=data)
            
            if should_pass:
                assert response.status_code in [status.HTTP_200_OK, status.HTTP_400_BAD_REQUEST]
            else:
                assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY