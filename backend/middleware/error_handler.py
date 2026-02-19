import logging
import traceback
from fastapi import Request, HTTPException
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError
from starlette.exceptions import HTTPException as StarletteHTTPException
from sqlalchemy.exc import SQLAlchemyError
import json
from datetime import datetime
from typing import Dict, Any

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class ErrorHandler:
    def __init__(self):
        self.error_counts = {}
    
    async def handle_validation_error(self, request: Request, exc: RequestValidationError):
        """Handle Pydantic validation errors"""
        error_details = []
        for error in exc.errors():
            error_details.append({
                "field": " -> ".join(str(loc) for loc in error["loc"]),
                "message": error["msg"],
                "type": error["type"]
            })
        
        error_response = {
            "error": "Validation Error",
            "message": "Invalid request data",
            "details": error_details,
            "timestamp": datetime.utcnow().isoformat(),
            "path": request.url.path,
            "method": request.method
        }
        
        logger.warning(f"Validation error: {json.dumps(error_response)}")
        return JSONResponse(
            status_code=422,
            content=error_response
        )
    
    async def handle_http_exception(self, request: Request, exc: HTTPException):
        """Handle HTTP exceptions"""
        error_response = {
            "error": "HTTP Error",
            "message": exc.detail if isinstance(exc.detail, str) else "An error occurred",
            "status_code": exc.status_code,
            "timestamp": datetime.utcnow().isoformat(),
            "path": request.url.path,
            "method": request.method
        }
        
        # Add additional details if available
        if isinstance(exc.detail, dict):
            error_response.update(exc.detail)
        
        logger.warning(f"HTTP error {exc.status_code}: {json.dumps(error_response)}")
        return JSONResponse(
            status_code=exc.status_code,
            content=error_response
        )
    
    async def handle_sqlalchemy_error(self, request: Request, exc: SQLAlchemyError):
        """Handle database errors"""
        error_response = {
            "error": "Database Error",
            "message": "A database error occurred",
            "timestamp": datetime.utcnow().isoformat(),
            "path": request.url.path,
            "method": request.method
        }
        
        # Log the full error for debugging
        logger.error(f"Database error: {str(exc)}")
        logger.error(f"Traceback: {traceback.format_exc()}")
        
        return JSONResponse(
            status_code=500,
            content=error_response
        )
    
    async def handle_generic_exception(self, request: Request, exc: Exception):
        """Handle all other exceptions"""
        error_response = {
            "error": "Internal Server Error",
            "message": "An unexpected error occurred",
            "timestamp": datetime.utcnow().isoformat(),
            "path": request.url.path,
            "method": request.method
        }
        
        # Log the full error for debugging
        logger.error(f"Unexpected error: {str(exc)}")
        logger.error(f"Traceback: {traceback.format_exc()}")
        
        # Track error frequency
        error_type = type(exc).__name__
        self.error_counts[error_type] = self.error_counts.get(error_type, 0) + 1
        
        return JSONResponse(
            status_code=500,
            content=error_response
        )
    
    async def handle_rate_limit_exceeded(self, request: Request, exc):
        """Handle rate limiting errors"""
        error_response = {
            "error": "Rate Limit Exceeded",
            "message": "Too many requests. Please try again later.",
            "retry_after": getattr(exc, 'retry_after', 60),
            "timestamp": datetime.utcnow().isoformat(),
            "path": request.url.path,
            "method": request.method
        }
        
        logger.warning(f"Rate limit exceeded: {request.client.host}")
        return JSONResponse(
            status_code=429,
            content=error_response,
            headers={"Retry-After": str(error_response["retry_after"])}
        )
    
    def get_error_stats(self) -> Dict[str, Any]:
        """Get error statistics for monitoring"""
        return {
            "error_counts": self.error_counts,
            "total_errors": sum(self.error_counts.values()),
            "timestamp": datetime.utcnow().isoformat()
        }

# Global error handler instance
error_handler = ErrorHandler()

async def validation_exception_handler(request: Request, exc: RequestValidationError):
    return await error_handler.handle_validation_error(request, exc)

async def http_exception_handler(request: Request, exc: HTTPException):
    return await error_handler.handle_http_exception(request, exc)

async def sqlalchemy_exception_handler(request: Request, exc: SQLAlchemyError):
    return await error_handler.handle_sqlalchemy_error(request, exc)

async def generic_exception_handler(request: Request, exc: Exception):
    return await error_handler.handle_generic_exception(request, exc)

async def rate_limit_exception_handler(request: Request, exc):
    return await error_handler.handle_rate_limit_exceeded(request, exc) 