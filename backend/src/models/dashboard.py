"""
Dashboard models
"""
from typing import Optional
from uuid import uuid4

from sqlalchemy import Boolean, ForeignKey, Integer, String, Text, JSON
from sqlalchemy.orm import Mapped, mapped_column, relationship

from src.models.base import Base, TimestampMixin, TenantMixin


class Dashboard(Base, TimestampMixin, TenantMixin):
    """
    Dashboard model
    User-created dashboards for data visualization
    """
    __tablename__ = "dashboards"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )

    # Dashboard metadata
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)

    # Layout configuration (JSON)
    layout: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    # Example: {"columns": 12, "rows": "auto", "breakpoints": {...}}

    # Permissions
    is_public: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    owner_id: Mapped[str] = mapped_column(String(255), nullable=False, index=True)

    # Status
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    # Relationships
    widgets: Mapped[list["DashboardWidget"]] = relationship(
        "DashboardWidget",
        back_populates="dashboard",
        cascade="all, delete-orphan"
    )

    def __repr__(self) -> str:
        return f"<Dashboard(id={self.id}, name={self.name})>"


class DashboardWidget(Base, TimestampMixin):
    """
    Dashboard Widget model
    Individual widgets/charts in a dashboard
    """
    __tablename__ = "dashboard_widgets"

    id: Mapped[str] = mapped_column(
        String(36),
        primary_key=True,
        default=lambda: str(uuid4())
    )
    dashboard_id: Mapped[str] = mapped_column(
        String(36),
        ForeignKey("dashboards.id", ondelete="CASCADE"),
        nullable=False
    )

    # Widget configuration
    widget_type: Mapped[str] = mapped_column(String(50), nullable=False)
    # Types: line_chart, bar_chart, pie_chart, table, metric, gauge, heatmap

    title: Mapped[str] = mapped_column(String(255), nullable=False)

    # Data source
    form_id: Mapped[str] = mapped_column(String(36), nullable=False, index=True)

    # Query/Filter configuration (JSON)
    data_config: Mapped[dict] = mapped_column(JSON, nullable=False)
    # Example: {"fields": ["field1", "field2"], "filters": {...}, "aggregation": "sum"}

    # Display configuration (JSON)
    display_config: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    # Example: {"color": "#FF0000", "showLegend": true, "xAxis": "date"}

    # Position in dashboard
    position_x: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    position_y: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    width: Mapped[int] = mapped_column(Integer, default=4, nullable=False)  # Grid units
    height: Mapped[int] = mapped_column(Integer, default=3, nullable=False)  # Grid units

    # Refresh rate (seconds)
    refresh_interval: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)

    # Relationships
    dashboard: Mapped["Dashboard"] = relationship("Dashboard", back_populates="widgets")

    def __repr__(self) -> str:
        return f"<DashboardWidget(id={self.id}, type={self.widget_type}, title={self.title})>"
