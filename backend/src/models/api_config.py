"""
API Configuration models
"""
from typing import Optional
from uuid import uuid4

from sqlalchemy import Boolean, ForeignKey, String, Text, JSON
from sqlalchemy.orm import Mapped, mapped_column

from src.models.base import Base, TimestampMixin, TenantMixin


class APIConfiguration(Base, TimestampMixin, TenantMixin):
    """
    API Configuration model
    Stores configuration for auto-generated APIs
    """
    __tablename__ = "api_configurations"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )
    form_id: Mapped[str] = mapped_column(String(36), nullable=False, index=True)
    api_key: Mapped[str] = mapped_column(String(255), nullable=False, unique=True, index=True)

    # API Settings
    endpoint_path: Mapped[str] = mapped_column(String(255), nullable=False, unique=True)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    require_authentication: Mapped[bool] = mapped_column(Boolean, default=True)

    # Rate limiting
    rate_limit: Mapped[Optional[int]] = mapped_column(nullable=True)  # requests per minute
    daily_quota: Mapped[Optional[int]] = mapped_column(nullable=True)  # requests per day

    # Allowed operations (JSON)
    allowed_operations: Mapped[dict] = mapped_column(
        JSON,
        default={"create": True, "read": True, "update": False, "delete": False},
        nullable=False
    )

    # Webhook configuration
    webhook_url: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    webhook_events: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)

    # Metadata
    created_by: Mapped[str] = mapped_column(String(255), nullable=False)

    def __repr__(self) -> str:
        return f"<APIConfiguration(id={self.id}, endpoint={self.endpoint_path})>"
