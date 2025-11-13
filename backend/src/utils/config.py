"""
Application configuration
"""
import os
from functools import lru_cache
from typing import Optional

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Application settings"""

    # Environment
    ENVIRONMENT: str = os.getenv("ENVIRONMENT", "dev")

    # AWS Configuration
    AWS_REGION: str = os.getenv("AWS_REGION", "us-east-1")

    # Database
    DB_SECRET_ARN: str = os.getenv("DB_SECRET_ARN", "")

    # DynamoDB Tables
    FORM_DEFINITIONS_TABLE: str = os.getenv("FORM_DEFINITIONS_TABLE", "")
    API_CONFIGURATIONS_TABLE: str = os.getenv("API_CONFIGURATIONS_TABLE", "")
    DATA_QUALITY_RULES_TABLE: str = os.getenv("DATA_QUALITY_RULES_TABLE", "")
    DASHBOARD_CONFIGURATIONS_TABLE: str = os.getenv("DASHBOARD_CONFIGURATIONS_TABLE", "")

    # S3
    DATA_BUCKET: str = os.getenv("DATA_BUCKET", "")

    # Cognito
    COGNITO_USER_POOL_ID: str = os.getenv("COGNITO_USER_POOL_ID", "")
    COGNITO_CLIENT_ID: str = os.getenv("COGNITO_CLIENT_ID", "")

    # CORS
    ALLOWED_ORIGINS: str = os.getenv("ALLOWED_ORIGINS", "*")

    # Security
    JWT_SECRET_KEY: str = os.getenv("JWT_SECRET_KEY", "dev-secret-key-change-in-production")
    JWT_ALGORITHM: str = "RS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60

    # API
    API_RATE_LIMIT: int = 100  # requests per minute
    API_DAILY_QUOTA: int = 10000

    # Logging
    LOG_LEVEL: str = os.getenv("LOG_LEVEL", "INFO")

    class Config:
        env_file = ".env"
        case_sensitive = True


@lru_cache()
def get_settings() -> Settings:
    """Get cached settings instance"""
    return Settings()
