"""
Database connection and session management
"""
import json
from typing import AsyncGenerator, Optional

import boto3
from sqlalchemy import create_engine
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine, async_sessionmaker
from sqlalchemy.orm import sessionmaker

from src.models.base import Base
from src.utils.config import get_settings
from src.utils.logger import get_logger

settings = get_settings()
logger = get_logger(__name__)

# Database engine and session
engine: Optional[object] = None
async_session_maker: Optional[async_sessionmaker] = None


async def get_db_credentials() -> dict:
    """
    Get database credentials from AWS Secrets Manager

    Returns:
        Dictionary with database connection details
    """
    try:
        secrets_client = boto3.client(
            "secretsmanager",
            region_name=settings.AWS_REGION
        )

        response = secrets_client.get_secret_value(SecretId=settings.DB_SECRET_ARN)
        secret = json.loads(response["SecretString"])

        return secret
    except Exception as e:
        logger.error(f"Error fetching database credentials: {e}")
        raise


async def get_database_url() -> str:
    """
    Construct database URL from credentials

    Returns:
        PostgreSQL connection URL
    """
    if settings.ENVIRONMENT == "local":
        # For local development
        return "postgresql+asyncpg://postgres:postgres@localhost:5432/apimanager"

    credentials = await get_db_credentials()

    return (
        f"postgresql+asyncpg://{credentials['username']}:{credentials['password']}"
        f"@{credentials['host']}:{credentials['port']}/{credentials['dbname']}"
    )


async def init_db() -> None:
    """
    Initialize database connection and create tables
    """
    global engine, async_session_maker

    try:
        logger.info("Initializing database connection...")

        database_url = await get_database_url()

        # Create async engine
        engine = create_async_engine(
            database_url,
            echo=settings.ENVIRONMENT == "local",
            pool_pre_ping=True,
            pool_size=5,
            max_overflow=10,
        )

        # Create session maker
        async_session_maker = async_sessionmaker(
            engine,
            class_=AsyncSession,
            expire_on_commit=False,
        )

        # Create tables
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)

        logger.info("Database initialized successfully")

    except Exception as e:
        logger.error(f"Error initializing database: {e}")
        raise


async def close_db() -> None:
    """
    Close database connections
    """
    global engine

    if engine:
        logger.info("Closing database connection...")
        await engine.dispose()
        logger.info("Database connection closed")


async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """
    Get database session

    Yields:
        Database session
    """
    if async_session_maker is None:
        await init_db()

    async with async_session_maker() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise
        finally:
            await session.close()
