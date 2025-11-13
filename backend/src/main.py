"""
SierraLab API Manager - Main Application Entry Point
FastAPI application with Lambda handler
"""
import os
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from mangum import Mangum

from src.api.routes import forms, api_config, data_quality, dashboards, data
from src.middleware.auth import AuthMiddleware
from src.middleware.logging import LoggingMiddleware
from src.middleware.error_handler import ErrorHandlerMiddleware
from src.utils.database import init_db, close_db
from src.utils.logger import get_logger

logger = get_logger(__name__)

@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Application lifespan manager
    Handles startup and shutdown events
    """
    # Startup
    logger.info("Starting application...")
    await init_db()
    logger.info("Application started successfully")

    yield

    # Shutdown
    logger.info("Shutting down application...")
    await close_db()
    logger.info("Application shut down successfully")


# Create FastAPI application
app = FastAPI(
    title="SierraLab API Manager",
    description="Dynamic form builder with API generation, data quality, and dashboards",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan
)

# CORS Configuration
allowed_origins = os.getenv("ALLOWED_ORIGINS", "*").split(",")
app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Custom Middleware
app.add_middleware(LoggingMiddleware)
app.add_middleware(ErrorHandlerMiddleware)
app.add_middleware(AuthMiddleware)

# Include Routers
app.include_router(forms.router, prefix="/api/v1/forms", tags=["Forms"])
app.include_router(api_config.router, prefix="/api/v1/api-config", tags=["API Configuration"])
app.include_router(data_quality.router, prefix="/api/v1/data-quality", tags=["Data Quality"])
app.include_router(dashboards.router, prefix="/api/v1/dashboards", tags=["Dashboards"])
app.include_router(data.router, prefix="/api/v1/data", tags=["Data Management"])

# Health Check Endpoint
@app.get("/health", tags=["Health"])
async def health_check():
    """Health check endpoint"""
    return JSONResponse(
        status_code=200,
        content={
            "status": "healthy",
            "service": "sierralab-apimanager",
            "version": "1.0.0"
        }
    )

# Root Endpoint
@app.get("/", tags=["Root"])
async def root():
    """Root endpoint"""
    return {
        "message": "SierraLab API Manager",
        "version": "1.0.0",
        "docs": "/docs",
        "health": "/health"
    }

# Lambda Handler
handler = Mangum(app, lifespan="off")

# For local development with uvicorn
if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )
