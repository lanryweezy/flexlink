"""
Enhanced security middleware and validation
"""
import logging
import time
from datetime import datetime, timedelta
from typing import Dict, Any, Optional, List
from fastapi import Request, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from fastapi.middleware.base import BaseHTTPMiddleware
from starlette.responses import Response
import hashlib
import hmac
import secrets
from cryptography.fernet import Fernet
import re
from pydantic import BaseModel, validator
import ipaddress

logger = logging.getLogger(__name__)

class SecurityConfig:
    """Security configuration settings"""
    # Rate limiting
    RATE_LIMIT_REQUESTS = 60
    RATE_LIMIT_WINDOW = 60  # seconds
    
    # Password requirements
    PASSWORD_MIN_LENGTH = 8
    PASSWORD_REQUIRE_UPPERCASE = True
    PASSWORD_REQUIRE_LOWERCASE = True
    PASSWORD_REQUIRE_DIGITS = True
    PASSWORD_REQUIRE_SPECIAL = True
    
    # Session security
    SESSION_TIMEOUT = 3600  # 1 hour
    MAX_LOGIN_ATTEMPTS = 5
    LOCKOUT_DURATION = 1800  # 30 minutes
    
    # Input validation
    MAX_REQUEST_SIZE = 10 * 1024 * 1024  # 10MB
    MAX_JSON_DEPTH = 10
    
    # Allowed IP ranges (for Nigerian users primarily)
    ALLOWED_COUNTRIES = ['NG', 'US', 'GB', 'CA']
    
    # Sensitive data patterns
    SENSITIVE_PATTERNS = [
        r'\b(?:\d{4}[-\s]?){3}\d{4}\b',  # Credit card numbers
        r'\b(?:sk_live_|sk_test_)\w+',    # API keys
        r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',  # Emails in logs
    ]


class SecurityMiddleware(BaseHTTPMiddleware):
    """Enhanced security middleware"""
    
    def __init__(self, app, config: SecurityConfig = None):
        super().__init__(app)
        self.config = config or SecurityConfig()
        self.rate_limit_store: Dict[str, List[float]] = {}
        self.failed_attempts: Dict[str, Dict[str, Any]] = {}
    
    async def dispatch(self, request: Request, call_next):
        # Security checks
        await self._check_request_size(request)
        await self._check_rate_limit(request)
        await self._check_suspicious_patterns(request)
        
        # Add security headers
        response = await call_next(request)
        self._add_security_headers(response)
        
        return response
    
    async def _check_request_size(self, request: Request):
        """Check request size limits"""
        content_length = request.headers.get('content-length')
        if content_length and int(content_length) > self.config.MAX_REQUEST_SIZE:
            raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail="Request too large"
            )
    
    async def _check_rate_limit(self, request: Request):
        """Check rate limiting"""
        client_ip = self._get_client_ip(request)
        now = time.time()
        
        # Clean old entries
        if client_ip in self.rate_limit_store:
            self.rate_limit_store[client_ip] = [
                timestamp for timestamp in self.rate_limit_store[client_ip]
                if now - timestamp < self.config.RATE_LIMIT_WINDOW
            ]
        else:
            self.rate_limit_store[client_ip] = []
        
        # Check rate limit
        if len(self.rate_limit_store[client_ip]) >= self.config.RATE_LIMIT_REQUESTS:
            logger.warning(f"Rate limit exceeded for IP: {client_ip}")
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail="Rate limit exceeded"
            )
        
        # Record this request
        self.rate_limit_store[client_ip].append(now)
    
    async def _check_suspicious_patterns(self, request: Request):
        """Check for suspicious patterns in requests"""
        # Check for SQL injection patterns
        query_params = str(request.query_params)
        if self._contains_sql_injection(query_params):
            logger.warning(f"Suspicious SQL pattern detected from IP: {self._get_client_ip(request)}")
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid request"
            )
        
        # Check user agent
        user_agent = request.headers.get('user-agent', '')
        if self._is_suspicious_user_agent(user_agent):
            logger.warning(f"Suspicious user agent: {user_agent}")
            # Don't block, just log for now
    
    def _contains_sql_injection(self, text: str) -> bool:
        """Check for SQL injection patterns"""
        patterns = [
            r"(\bUNION\b.*\bSELECT\b)",
            r"(\bSELECT\b.*\bFROM\b)",
            r"(\bINSERT\b.*\bINTO\b)",
            r"(\bDELETE\b.*\bFROM\b)",
            r"(\bDROP\b.*\bTABLE\b)",
            r"(\b(OR|AND)\b.*\b\d+\s*=\s*\d+)",
            r"('.*OR.*'.*=.*')",
        ]
        
        for pattern in patterns:
            if re.search(pattern, text, re.IGNORECASE):
                return True
        return False
    
    def _is_suspicious_user_agent(self, user_agent: str) -> bool:
        """Check for suspicious user agents"""
        suspicious_agents = [
            'sqlmap', 'nikto', 'nmap', 'masscan', 'zap',
            'burp', 'w3af', 'skipfish', 'arachni'
        ]
        return any(agent in user_agent.lower() for agent in suspicious_agents)
    
    def _get_client_ip(self, request: Request) -> str:
        """Get client IP address"""
        # Check for forwarded headers
        forwarded_for = request.headers.get('x-forwarded-for')
        if forwarded_for:
            return forwarded_for.split(',')[0].strip()
        
        real_ip = request.headers.get('x-real-ip')
        if real_ip:
            return real_ip
        
        return request.client.host if request.client else 'unknown'
    
    def _add_security_headers(self, response: Response):
        """Add security headers to response"""
        headers = {
            'X-Content-Type-Options': 'nosniff',
            'X-Frame-Options': 'DENY',
            'X-XSS-Protection': '1; mode=block',
            'Strict-Transport-Security': 'max-age=31536000; includeSubDomains',
            'Referrer-Policy': 'strict-origin-when-cross-origin',
            'Content-Security-Policy': "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'",
        }
        
        for header, value in headers.items():
            response.headers[header] = value


class PasswordValidator:
    """Password validation utility"""
    
    @staticmethod
    def validate_password(password: str) -> tuple[bool, list[str]]:
        """Validate password strength"""
        errors = []
        
        if len(password) < SecurityConfig.PASSWORD_MIN_LENGTH:
            errors.append(f"Password must be at least {SecurityConfig.PASSWORD_MIN_LENGTH} characters long")
        
        if SecurityConfig.PASSWORD_REQUIRE_UPPERCASE and not re.search(r'[A-Z]', password):
            errors.append("Password must contain at least one uppercase letter")
        
        if SecurityConfig.PASSWORD_REQUIRE_LOWERCASE and not re.search(r'[a-z]', password):
            errors.append("Password must contain at least one lowercase letter")
        
        if SecurityConfig.PASSWORD_REQUIRE_DIGITS and not re.search(r'\d', password):
            errors.append("Password must contain at least one digit")
        
        if SecurityConfig.PASSWORD_REQUIRE_SPECIAL and not re.search(r'[!@#$%^&*(),.?":{}|<>]', password):
            errors.append("Password must contain at least one special character")
        
        # Check for common patterns
        if password.lower() in ['password', '123456', 'qwerty', 'admin']:
            errors.append("Password is too common")
        
        return len(errors) == 0, errors


class InputValidator:
    """Input validation utilities"""
    
    @staticmethod
    def validate_nigerian_phone(phone: str) -> bool:
        """Validate Nigerian phone number"""
        # Remove spaces and special characters
        phone = re.sub(r'[^\d+]', '', phone)
        
        # Nigerian phone patterns
        patterns = [
            r'^\+234[789]\d{9}$',    # +234 format
            r'^234[789]\d{9}$',      # 234 format
            r'^0[789]\d{9}$',        # 0 prefix format
            r'^[789]\d{9}$',         # Without prefix
        ]
        
        return any(re.match(pattern, phone) for pattern in patterns)
    
    @staticmethod
    def validate_amount(amount: float, min_amount: float = 1.0, max_amount: float = 1000000.0) -> bool:
        """Validate transaction amount"""
        return min_amount <= amount <= max_amount
    
    @staticmethod
    def validate_bank_account(account_number: str) -> bool:
        """Validate Nigerian bank account number"""
        return re.match(r'^\d{10}$', account_number) is not None
    
    @staticmethod
    def sanitize_input(input_str: str) -> str:
        """Sanitize user input"""
        # Remove potential XSS characters
        input_str = re.sub(r'[<>&"\']', '', input_str)
        
        # Remove excessive whitespace
        input_str = ' '.join(input_str.split())
        
        return input_str.strip()


class DataEncryption:
    """Data encryption utilities"""
    
    def __init__(self, key: bytes):
        self.fernet = Fernet(key)
    
    def encrypt(self, data: str) -> str:
        """Encrypt sensitive data"""
        return self.fernet.encrypt(data.encode()).decode()
    
    def decrypt(self, encrypted_data: str) -> str:
        """Decrypt sensitive data"""
        return self.fernet.decrypt(encrypted_data.encode()).decode()
    
    @staticmethod
    def generate_key() -> bytes:
        """Generate a new encryption key"""
        return Fernet.generate_key()
    
    @staticmethod
    def hash_password(password: str) -> str:
        """Hash password with salt"""
        import bcrypt
        salt = bcrypt.gensalt()
        return bcrypt.hashpw(password.encode('utf-8'), salt).decode('utf-8')
    
    @staticmethod
    def verify_password(password: str, hashed: str) -> bool:
        """Verify password against hash"""
        import bcrypt
        return bcrypt.checkpw(password.encode('utf-8'), hashed.encode('utf-8'))


class WebhookValidator:
    """Webhook signature validation"""
    
    @staticmethod
    def validate_paystack_signature(payload: bytes, signature: str, secret: str) -> bool:
        """Validate Paystack webhook signature"""
        expected_signature = hmac.new(
            secret.encode('utf-8'),
            payload,
            hashlib.sha512
        ).hexdigest()
        
        return hmac.compare_digest(signature, expected_signature)
    
    @staticmethod
    def validate_mono_signature(payload: bytes, signature: str, secret: str) -> bool:
        """Validate Mono webhook signature"""
        expected_signature = hmac.new(
            secret.encode('utf-8'),
            payload,
            hashlib.sha256
        ).hexdigest()
        
        return hmac.compare_digest(signature, f"sha256={expected_signature}")


# Pydantic models for enhanced validation
class NigerianPhoneNumber(BaseModel):
    """Nigerian phone number validator"""
    phone: str
    
    @validator('phone')
    def validate_phone(cls, v):
        if not InputValidator.validate_nigerian_phone(v):
            raise ValueError('Invalid Nigerian phone number')
        return v


class SecurePassword(BaseModel):
    """Secure password validator"""
    password: str
    
    @validator('password')
    def validate_password(cls, v):
        is_valid, errors = PasswordValidator.validate_password(v)
        if not is_valid:
            raise ValueError('; '.join(errors))
        return v


class TransactionAmount(BaseModel):
    """Transaction amount validator"""
    amount: float
    
    @validator('amount')
    def validate_amount(cls, v):
        if not InputValidator.validate_amount(v):
            raise ValueError('Invalid transaction amount')
        return v


# Security utility functions
def generate_secure_token(length: int = 32) -> str:
    """Generate a secure random token"""
    return secrets.token_urlsafe(length)


def mask_sensitive_data(data: str, mask_char: str = '*', visible_chars: int = 4) -> str:
    """Mask sensitive data for logging"""
    if len(data) <= visible_chars:
        return mask_char * len(data)
    
    return data[:visible_chars] + mask_char * (len(data) - visible_chars)


def log_security_event(event_type: str, details: dict, severity: str = "INFO"):
    """Log security events"""
    logger.log(
        getattr(logging, severity),
        f"SECURITY_EVENT: {event_type} - {details}"
    )