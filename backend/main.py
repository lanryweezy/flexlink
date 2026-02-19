from fastapi import FastAPI, Request, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.trustedhost import TrustedHostMiddleware
from fastapi.responses import JSONResponse
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
from sqlalchemy.exc import SQLAlchemyError
from pydantic import ValidationError
import logging
import os
from datetime import datetime

# Import routes
try:
    from routes import user, mono, nibss, billers, ai
except ImportError:
    # Create placeholder routers if modules don't exist
    from fastapi import APIRouter
    user = APIRouter()
    mono = APIRouter()
    nibss = APIRouter()
    billers = APIRouter()
    ai = APIRouter()

# Import the ticketing router
try:
    from .ticketing_api import router as ticketing_router
except ImportError:
    try:
        from ticketing_api import router as ticketing_router
    except ImportError:
        # Create a placeholder router if the module doesn't exist
        ticketing_router = APIRouter(prefix="/api/ticketing")

# Import error handlers
try:
    from middleware.error_handler import (
        error_handler,
        validation_exception_handler,
        http_exception_handler,
        sqlalchemy_exception_handler,
        generic_exception_handler,
        rate_limit_exception_handler
    )
except ImportError:
    # Create simple error handlers if modules don't exist
    error_handler = type('ErrorHandler', (), {'get_error_stats': lambda: {'errors': 0}})()
    
    def validation_exception_handler(request, exc):
        return JSONResponse(status_code=422, content={'detail': str(exc)})
        
    def http_exception_handler(request, exc):
        return JSONResponse(status_code=exc.status_code, content={'detail': exc.detail})
        
    def sqlalchemy_exception_handler(request, exc):
        return JSONResponse(status_code=500, content={'detail': 'Database error'})
        
    def generic_exception_handler(request, exc):
        return JSONResponse(status_code=500, content={'detail': str(exc)})
        
    def rate_limit_exception_handler(request, exc):
        return JSONResponse(status_code=429, content={'detail': 'Too many requests'})

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('flexlink.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# Create FastAPI app
app = FastAPI(
    title="Flexlink Backend API",
    description="Nigerian Fintech Backend API for Cross-platform Financial Services",
    version="1.0.0",
    docs_url="/docs" if os.getenv("ENVIRONMENT") != "production" else None,
    redoc_url="/redoc" if os.getenv("ENVIRONMENT") != "production" else None
)

# Environment configuration
ENVIRONMENT = os.getenv("ENVIRONMENT", "development")
DEBUG = ENVIRONMENT == "development"

# CORS Configuration
origins = [
    "https://flexlink.ng",  # Production domain
    "https://www.flexlink.ng",
    "http://localhost:3000",  # Local development
    "http://localhost:8080",  # Flutter web
    "capacitor://localhost",  # Capacitor
    "ionic://localhost",      # Ionic
]

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allow_headers=["*"],
    expose_headers=["X-Total-Count", "X-Rate-Limit-Remaining"]
)

# Add Trusted Host middleware for production
if ENVIRONMENT == "production":
    app.add_middleware(
        TrustedHostMiddleware,
        allowed_hosts=[
            "flexlink.ng",
            "www.flexlink.ng",
            "api.flexlink.ng"
        ]
    )

# Rate limiting configuration
limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter

# Register exception handlers
app.add_exception_handler(ValidationError, validation_exception_handler)
app.add_exception_handler(HTTPException, http_exception_handler)
app.add_exception_handler(SQLAlchemyError, sqlalchemy_exception_handler)
app.add_exception_handler(RateLimitExceeded, rate_limit_exception_handler)
app.add_exception_handler(Exception, generic_exception_handler)

# Include routers
app.include_router(user, prefix="/api/v1")
app.include_router(mono, prefix="/api/v1")
app.include_router(nibss, prefix="/api/v1")
app.include_router(billers, prefix="/api/v1")
app.include_router(ai, prefix="/api/v1")
app.include_router(ticketing_router)  # Already has /api/ticketing prefix

# Middleware for request logging
@app.middleware("http")
async def log_requests(request: Request, call_next):
    start_time = datetime.utcnow()
    
    # Log request
    logger.info(f"Request: {request.method} {request.url.path} from {request.client.host}")
    
    # Process request
    response = await call_next(request)
    
    # Log response
    process_time = (datetime.utcnow() - start_time).total_seconds()
    logger.info(f"Response: {response.status_code} in {process_time:.3f}s")
    
    # Add custom headers
    response.headers["X-Process-Time"] = str(process_time)
    response.headers["X-Environment"] = ENVIRONMENT
    
    return response

# Health check endpoint
@app.get("/health")
async def health_check():
    """Health check endpoint for monitoring"""
    return {
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "environment": ENVIRONMENT,
        "version": "1.0.0"
    }

# Root endpoint
@app.get("/")
async def root():
    """Root endpoint with API information"""
    return {
        "message": "Welcome to Flexlink Backend API",
        "description": "Nigerian Fintech Backend for Cross-platform Financial Services",
        "version": "1.0.0",
        "environment": ENVIRONMENT,
        "docs": "/docs" if DEBUG else None,
        "health": "/health",
        "timestamp": datetime.utcnow().isoformat()
    }

# Error statistics endpoint (for monitoring)
@app.get("/api/v1/errors/stats")
async def get_error_stats():
    """Get error statistics for monitoring"""
    if ENVIRONMENT == "production":
        return {"error": "Not available in production"}
    return error_handler.get_error_stats()

# Startup event
@app.on_event("startup")
async def startup_event():
    """Application startup event"""
    logger.info(f"Starting Flexlink Backend API in {ENVIRONMENT} mode")
    logger.info(f"Environment variables loaded: {len([k for k in os.environ if k.startswith('FLEXLINK')])} Flexlink-specific vars")
    
    # Log configuration summary
    config_summary = {
        "environment": ENVIRONMENT,
        "debug": DEBUG,
        "cors_origins": len(origins),
        "rate_limiting": "enabled",
        "trusted_hosts": "enabled" if ENVIRONMENT == "production" else "disabled"
    }
    logger.info(f"Configuration: {config_summary}")

# Shutdown event
@app.on_event("shutdown")
async def shutdown_event():
    """Application shutdown event"""
    logger.info("Shutting down Flexlink Backend API")
    
    # Log final statistics
    error_stats = error_handler.get_error_stats()
    logger.info(f"Final error statistics: {error_stats}")

# Custom 404 handler
@app.exception_handler(404)
async def not_found_handler(request: Request, exc):
    return JSONResponse(
        status_code=404,
        content={
            "error": "Not Found",
            "message": f"The requested resource {request.url.path} was not found",
            "timestamp": datetime.utcnow().isoformat(),
            "path": request.url.path,
            "method": request.method
        }
    )

# Custom 500 handler
@app.exception_handler(500)
async def internal_server_error_handler(request: Request, exc):
    return JSONResponse(
        status_code=500,
        content={
            "error": "Internal Server Error",
            "message": "An unexpected error occurred",
            "timestamp": datetime.utcnow().isoformat(),
            "path": request.url.path,
            "method": request.method
        }
    )

if __name__ == "__main__":
    import uvicorn
    
    # Development server configuration
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8001,
        reload=DEBUG,
        log_level="info" if DEBUG else "warning"
    )
