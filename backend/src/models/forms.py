"""
Form models for dynamic form builder
"""
from datetime import datetime
from typing import Optional
from uuid import uuid4

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, String, Text, JSON
from sqlalchemy.orm import Mapped, mapped_column, relationship

from src.models.base import Base, TimestampMixin, TenantMixin


class Form(Base, TimestampMixin, TenantMixin):
    """
    Form definition model
    Stores the structure and metadata of forms
    """
    __tablename__ = "forms"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    schema_version: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    # Form settings
    allow_multiple_submissions: Mapped[bool] = mapped_column(Boolean, default=True)
    require_authentication: Mapped[bool] = mapped_column(Boolean, default=True)

    # Metadata
    created_by: Mapped[str] = mapped_column(String(255), nullable=False)

    # Relationships
    fields: Mapped[list["FormField"]] = relationship(
        "FormField",
        back_populates="form",
        cascade="all, delete-orphan"
    )
    submissions: Mapped[list["FormSubmission"]] = relationship(
        "FormSubmission",
        back_populates="form",
        cascade="all, delete-orphan"
    )

    def __repr__(self) -> str:
        return f"<Form(id={self.id}, name={self.name})>"


class FormField(Base, TimestampMixin):
    """
    Form field model
    Defines individual fields within a form
    """
    __tablename__ = "form_fields"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )
    form_id: Mapped[str] = mapped_column(
        String(36),
        ForeignKey("forms.id", ondelete="CASCADE"),
        nullable=False
    )

    # Field definition
    field_name: Mapped[str] = mapped_column(String(255), nullable=False)
    field_label: Mapped[str] = mapped_column(String(255), nullable=False)
    field_type: Mapped[str] = mapped_column(String(50), nullable=False)
    # Types: text, number, email, date, datetime, select, multiselect, checkbox, radio, textarea, file

    # Field configuration
    is_required: Mapped[bool] = mapped_column(Boolean, default=False)
    default_value: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    placeholder: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    help_text: Mapped[Optional[str]] = mapped_column(Text, nullable=True)

    # Validation rules (JSON)
    validation_rules: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    # Example: {"min": 0, "max": 100, "pattern": "^[A-Z]", "options": ["opt1", "opt2"]}

    # Display order
    order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    # Column in database (for data storage)
    column_name: Mapped[str] = mapped_column(String(255), nullable=False)

    # Relationships
    form: Mapped["Form"] = relationship("Form", back_populates="fields")

    def __repr__(self) -> str:
        return f"<FormField(id={self.id}, name={self.field_name}, type={self.field_type})>"


class FormSubmission(Base, TimestampMixin, TenantMixin):
    """
    Form submission model
    Stores submitted form data
    """
    __tablename__ = "form_submissions"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )
    form_id: Mapped[str] = mapped_column(
        String(36),
        ForeignKey("forms.id", ondelete="CASCADE"),
        nullable=False
    )

    # Submission data (JSON)
    data: Mapped[dict] = mapped_column(JSON, nullable=False)

    # Submission metadata
    submitted_by: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    submitted_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=datetime.utcnow,
        nullable=False
    )

    # Data quality status
    quality_score: Mapped[Optional[float]] = mapped_column(nullable=True)
    quality_issues: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)

    # Status
    status: Mapped[str] = mapped_column(
        String(50),
        default="submitted",
        nullable=False
    )
    # Status: submitted, validated, rejected, approved

    # Relationships
    form: Mapped["Form"] = relationship("Form", back_populates="submissions")

    def __repr__(self) -> str:
        return f"<FormSubmission(id={self.id}, form_id={self.form_id}, status={self.status})>"
