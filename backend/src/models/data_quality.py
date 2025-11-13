"""
Data Quality models
"""
from datetime import datetime
from typing import Optional
from uuid import uuid4

from sqlalchemy import DateTime, Float, ForeignKey, String, Text, JSON
from sqlalchemy.orm import Mapped, mapped_column

from src.models.base import Base, TimestampMixin, TenantMixin


class DataQualityRule(Base, TimestampMixin, TenantMixin):
    """
    Data Quality Rule model
    Defines quality rules for form fields/columns
    """
    __tablename__ = "data_quality_rules"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )
    form_id: Mapped[str] = mapped_column(String(36), nullable=False, index=True)
    field_name: Mapped[str] = mapped_column(String(255), nullable=False, index=True)

    # Rule definition
    rule_type: Mapped[str] = mapped_column(String(50), nullable=False)
    # Types: not_null, unique, range, pattern, custom_function, completeness, consistency

    rule_name: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)

    # Rule configuration (JSON)
    rule_config: Mapped[dict] = mapped_column(JSON, nullable=False)
    # Example: {"min": 0, "max": 100} or {"pattern": "^[A-Z]"} or {"function": "check_email"}

    # Severity
    severity: Mapped[str] = mapped_column(String(20), default="warning", nullable=False)
    # Levels: info, warning, error, critical

    # Status
    is_active: Mapped[bool] = mapped_column(default=True, nullable=False)

    # Metadata
    created_by: Mapped[str] = mapped_column(String(255), nullable=False)

    def __repr__(self) -> str:
        return f"<DataQualityRule(id={self.id}, name={self.rule_name}, type={self.rule_type})>"


class DataQualityResult(Base, TimestampMixin, TenantMixin):
    """
    Data Quality Result model
    Stores results of quality checks
    """
    __tablename__ = "data_quality_results"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )
    submission_id: Mapped[str] = mapped_column(String(36), nullable=False, index=True)
    rule_id: Mapped[str] = mapped_column(
        String(36),
        ForeignKey("data_quality_rules.id", ondelete="CASCADE"),
        nullable=False
    )

    # Result
    passed: Mapped[bool] = mapped_column(nullable=False)
    score: Mapped[Optional[float]] = mapped_column(Float, nullable=True)  # 0-100

    # Details
    error_message: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    affected_fields: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)

    # Execution metadata
    executed_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=datetime.utcnow,
        nullable=False
    )

    def __repr__(self) -> str:
        return f"<DataQualityResult(id={self.id}, passed={self.passed}, score={self.score})>"
