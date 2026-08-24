from datetime import datetime
from typing import Optional

from sqlalchemy import DateTime, ForeignKey, String, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.base import Base


class AssignedActivity(Base):
    __tablename__ = "assigned_activities"

    id: Mapped[int] = mapped_column(
        primary_key=True,
        autoincrement=True,
    )

    therapist_id: Mapped[int] = mapped_column(
        ForeignKey("therapists.id"),
        nullable=False,
    )

    patient_id: Mapped[int] = mapped_column(
        ForeignKey("patients.id"),
        nullable=False,
    )

    content_id: Mapped[int] = mapped_column(
        ForeignKey("recovery_content.id"),
        nullable=False,
    )

    note: Mapped[Optional[str]] = mapped_column(
        String(500),
        nullable=True,
    )

    assigned_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False,
    )