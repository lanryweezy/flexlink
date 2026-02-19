"""
Authentication and user management tests
"""
import pytest
from fastapi import status


class TestAuthentication:
    """Test authentication endpoints"""
    
    def test_user_registration_success(self, test_client, sample_user_data):
        """Test successful user registration"""
        response = test_client.post("/api/v1/users/register", json=sample_user_data)
        
        assert response.status_code == status.HTTP_201_CREATED
        data = response.json()
        assert data["email"] == sample_user_data["email"]
        assert data["first_name"] == sample_user_data["first_name"]
        assert "id" in data
        assert "hashed_password" not in data  # Should not return password
    
    def test_user_registration_duplicate_email(self, test_client, sample_user_data):
        """Test registration with duplicate email"""
        # Register user first time
        test_client.post("/api/v1/users/register", json=sample_user_data)
        
        # Try to register again with same email
        response = test_client.post("/api/v1/users/register", json=sample_user_data)
        
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "already registered" in response.json()["detail"].lower()
    
    def test_user_registration_invalid_email(self, test_client, sample_user_data):
        """Test registration with invalid email"""
        sample_user_data["email"] = "invalid-email"
        response = test_client.post("/api/v1/users/register", json=sample_user_data)
        
        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    
    def test_user_registration_weak_password(self, test_client, sample_user_data):
        """Test registration with weak password"""
        sample_user_data["password"] = "123"
        response = test_client.post("/api/v1/users/register", json=sample_user_data)
        
        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    
    def test_user_login_success(self, test_client):
        """Test successful user login"""
        login_data = {
            "email": "test@flexlink.com",
            "password": "TestPassword123!"
        }
        response = test_client.post("/api/v1/users/login", json=login_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "access_token" in data
        assert data["token_type"] == "bearer"
        assert "user" in data
    
    def test_user_login_invalid_email(self, test_client):
        """Test login with invalid email"""
        login_data = {
            "email": "nonexistent@flexlink.com",
            "password": "TestPassword123!"
        }
        response = test_client.post("/api/v1/users/login", json=login_data)
        
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
    
    def test_user_login_invalid_password(self, test_client):
        """Test login with invalid password"""
        login_data = {
            "email": "test@flexlink.com",
            "password": "WrongPassword"
        }
        response = test_client.post("/api/v1/users/login", json=login_data)
        
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
    
    def test_protected_endpoint_without_token(self, test_client):
        """Test accessing protected endpoint without token"""
        response = test_client.get("/api/v1/billers/transactions")
        
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
    
    def test_protected_endpoint_with_invalid_token(self, test_client):
        """Test accessing protected endpoint with invalid token"""
        headers = {"Authorization": "Bearer invalid_token"}
        response = test_client.get("/api/v1/billers/transactions", headers=headers)
        
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
    
    def test_protected_endpoint_with_valid_token(self, authenticated_client):
        """Test accessing protected endpoint with valid token"""
        response = authenticated_client.get("/api/v1/billers/transactions")
        
        # Should not return 401 (might be 200 with empty data or other valid response)
        assert response.status_code != status.HTTP_401_UNAUTHORIZED


class TestUserProfile:
    """Test user profile management"""
    
    def test_get_user_profile(self, authenticated_client):
        """Test getting user profile"""
        response = authenticated_client.get("/api/v1/users/profile")
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "email" in data
        assert "first_name" in data
        assert "last_name" in data
        assert "hashed_password" not in data
    
    def test_update_user_profile(self, authenticated_client):
        """Test updating user profile"""
        update_data = {
            "first_name": "Updated",
            "last_name": "Name"
        }
        response = authenticated_client.put("/api/v1/users/profile", json=update_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["first_name"] == "Updated"
        assert data["last_name"] == "Name"