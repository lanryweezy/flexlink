"""
Pytest configuration and fixtures for Flexlink backend tests
"""
import asyncio
import pytest
import tempfile
import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from fastapi.testclient import TestClient
from unittest.mock import Mock, patch

# Import your app components
from main import app
from database import Base, get_db
from auth import create_access_token
from models import User


# Test database setup
@pytest.fixture(scope="session")
def test_engine():
    """Create a test database engine"""
    # Use SQLite for testing
    test_db_url = "sqlite:///./test_flexlink.db"
    engine = create_engine(test_db_url, connect_args={"check_same_thread": False})
    Base.metadata.create_all(bind=engine)
    yield engine
    Base.metadata.drop_all(bind=engine)
    if os.path.exists("./test_flexlink.db"):
        os.remove("./test_flexlink.db")


@pytest.fixture(scope="session")
def test_db_session(test_engine):
    """Create a test database session"""
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=test_engine)
    session = TestingSessionLocal()
    yield session
    session.close()


@pytest.fixture
def test_client(test_db_session):
    """Create a test client with test database"""
    def override_get_db():
        try:
            yield test_db_session
        finally:
            pass
    
    app.dependency_overrides[get_db] = override_get_db
    client = TestClient(app)
    yield client
    app.dependency_overrides.clear()


@pytest.fixture
def test_user_token(test_db_session):
    """Create a test user and return JWT token"""
    # Create test user in database
    test_user = User(
        email="test@flexlink.com",
        first_name="Test",
        last_name="User",
        phone_number="08012345678",
        hashed_password="hashed_password_here"  # You should hash this properly
    )
    test_db_session.add(test_user)
    test_db_session.commit()
    test_db_session.refresh(test_user)
    
    # Generate JWT token
    token = create_access_token(data={"sub": test_user.email})
    return token


@pytest.fixture
def authenticated_client(test_client, test_user_token):
    """Create an authenticated test client"""
    test_client.headers.update({"Authorization": f"Bearer {test_user_token}"})
    return test_client


@pytest.fixture
def mock_paystack():
    """Mock Paystack API responses"""
    with patch("services.real_payment_service.requests") as mock_requests:
        mock_response = Mock()
        mock_response.status_code = 200
        mock_response.json.return_value = {
            "status": True,
            "message": "Transaction successful",
            "data": {
                "reference": "test_ref_123",
                "amount": 10000,
                "status": "success"
            }
        }
        mock_requests.post.return_value = mock_response
        mock_requests.get.return_value = mock_response
        yield mock_requests


@pytest.fixture
def mock_vtpass():
    """Mock VTPass API responses"""
    with patch("services.billers_service.requests") as mock_requests:
        mock_response = Mock()
        mock_response.status_code = 200
        mock_response.json.return_value = {
            "code": "000",
            "content": {
                "transactions": {
                    "status": "delivered",
                    "transactionId": "test_transaction_123",
                    "amount": "100"
                }
            }
        }
        mock_requests.post.return_value = mock_response
        yield mock_requests


@pytest.fixture
def mock_mono():
    """Mock Mono API responses"""
    with patch("services.mono_service.requests") as mock_requests:
        mock_response = Mock()
        mock_response.status_code = 200
        mock_response.json.return_value = {
            "data": {
                "accounts": [
                    {
                        "id": "test_account_123",
                        "name": "GTBank Savings",
                        "balance": 50000,
                        "currency": "NGN"
                    }
                ]
            }
        }
        mock_requests.get.return_value = mock_response
        yield mock_requests


@pytest.fixture
def mock_gemini():
    """Mock Google Gemini API responses"""
    with patch("services.gemini_service.genai") as mock_genai:
        mock_model = Mock()
        mock_response = Mock()
        mock_response.text = '{"action": "simple_response", "parameters": {"message": "Test AI response"}, "summary": "This is a test response"}'
        mock_model.generate_content.return_value = mock_response
        mock_genai.GenerativeModel.return_value = mock_model
        yield mock_genai


@pytest.fixture(scope="session")
def event_loop():
    """Create an instance of the default event loop for the test session."""
    loop = asyncio.get_event_loop_policy().new_event_loop()
    yield loop
    loop.close()


# Test data fixtures
@pytest.fixture
def sample_user_data():
    """Sample user registration data"""
    return {
        "email": "newuser@flexlink.com",
        "password": "SecurePassword123!",
        "first_name": "New",
        "last_name": "User",
        "phone_number": "08087654321"
    }


@pytest.fixture
def sample_airtime_data():
    """Sample airtime purchase data"""
    return {
        "phone_number": "08012345678",
        "amount": 100.0,
        "network": "mtn"
    }


@pytest.fixture
def sample_data_purchase():
    """Sample data purchase data"""
    return {
        "phone_number": "08012345678",
        "amount": 200.0,
        "network": "airtel",
        "bundle": "1gb"
    }


@pytest.fixture
def sample_electricity_data():
    """Sample electricity payment data"""
    return {
        "meter_number": "12345678901",
        "amount": 500.0,
        "disco": "ikeja"
    }"""
Pytest configuration and fixtures for Flexlink backend tests
"""
import asyncio
import pytest
import tempfile
import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from fastapi.testclient import TestClient
from unittest.mock import Mock, patch

# Import your app components
from main import app
from database import Base, get_db
from auth import create_access_token
from models import User


# Test database setup
@pytest.fixture(scope="session")
def test_engine():
    """Create a test database engine"""
    # Use SQLite for testing
    test_db_url = "sqlite:///./test_flexlink.db"
    engine = create_engine(test_db_url, connect_args={"check_same_thread": False})
    Base.metadata.create_all(bind=engine)
    yield engine
    Base.metadata.drop_all(bind=engine)
    if os.path.exists("./test_flexlink.db"):
        os.remove("./test_flexlink.db")


@pytest.fixture(scope="session")
def test_db_session(test_engine):
    """Create a test database session"""
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=test_engine)
    session = TestingSessionLocal()
    yield session
    session.close()


@pytest.fixture
def test_client(test_db_session):
    """Create a test client with test database"""
    def override_get_db():
        try:
            yield test_db_session
        finally:
            pass
    
    app.dependency_overrides[get_db] = override_get_db
    client = TestClient(app)
    yield client
    app.dependency_overrides.clear()


@pytest.fixture
def test_user_token(test_db_session):
    """Create a test user and return JWT token"""
    # Create test user in database
    test_user = User(
        email="test@flexlink.com",
        first_name="Test",
        last_name="User",
        phone_number="08012345678",
        hashed_password="hashed_password_here"  # You should hash this properly
    )
    test_db_session.add(test_user)
    test_db_session.commit()
    test_db_session.refresh(test_user)
    
    # Generate JWT token
    token = create_access_token(data={"sub": test_user.email})
    return token


@pytest.fixture
def authenticated_client(test_client, test_user_token):
    """Create an authenticated test client"""
    test_client.headers.update({"Authorization": f"Bearer {test_user_token}"})
    return test_client


@pytest.fixture
def mock_paystack():
    """Mock Paystack API responses"""
    with patch("services.real_payment_service.requests") as mock_requests:
        mock_response = Mock()
        mock_response.status_code = 200
        mock_response.json.return_value = {
            "status": True,
            "message": "Transaction successful",
            "data": {
                "reference": "test_ref_123",
                "amount": 10000,
                "status": "success"
            }
        }
        mock_requests.post.return_value = mock_response
        mock_requests.get.return_value = mock_response
        yield mock_requests


@pytest.fixture
def mock_vtpass():
    """Mock VTPass API responses"""
    with patch("services.billers_service.requests") as mock_requests:
        mock_response = Mock()
        mock_response.status_code = 200
        mock_response.json.return_value = {
            "code": "000",
            "content": {
                "transactions": {
                    "status": "delivered",
                    "transactionId": "test_transaction_123",
                    "amount": "100"
                }
            }
        }
        mock_requests.post.return_value = mock_response
        yield mock_requests


@pytest.fixture
def mock_mono():
    """Mock Mono API responses"""
    with patch("services.mono_service.requests") as mock_requests:
        mock_response = Mock()
        mock_response.status_code = 200
        mock_response.json.return_value = {
            "data": {
                "accounts": [
                    {
                        "id": "test_account_123",
                        "name": "GTBank Savings",
                        "balance": 50000,
                        "currency": "NGN"
                    }
                ]
            }
        }
        mock_requests.get.return_value = mock_response
        yield mock_requests


@pytest.fixture
def mock_gemini():
    """Mock Google Gemini API responses"""
    with patch("services.gemini_service.genai") as mock_genai:
        mock_model = Mock()
        mock_response = Mock()
        mock_response.text = '{"action": "simple_response", "parameters": {"message": "Test AI response"}, "summary": "This is a test response"}'
        mock_model.generate_content.return_value = mock_response
        mock_genai.GenerativeModel.return_value = mock_model
        yield mock_genai


@pytest.fixture(scope="session")
def event_loop():
    """Create an instance of the default event loop for the test session."""
    loop = asyncio.get_event_loop_policy().new_event_loop()
    yield loop
    loop.close()


# Test data fixtures
@pytest.fixture
def sample_user_data():
    """Sample user registration data"""
    return {
        "email": "newuser@flexlink.com",
        "password": "SecurePassword123!",
        "first_name": "New",
        "last_name": "User",
        "phone_number": "08087654321"
    }


@pytest.fixture
def sample_airtime_data():
    """Sample airtime purchase data"""
    return {
        "phone_number": "08012345678",
        "amount": 100.0,
        "network": "mtn"
    }


@pytest.fixture
def sample_data_purchase():
    """Sample data purchase data"""
    return {
        "phone_number": "08012345678",
        "amount": 200.0,
        "network": "airtel",
        "bundle": "1gb"
    }


@pytest.fixture
def sample_electricity_data():
    """Sample electricity payment data"""
    return {
        "meter_number": "12345678901",
        "amount": 500.0,
        "disco": "ikeja"
    }