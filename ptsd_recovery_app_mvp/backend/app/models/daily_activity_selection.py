from datetime import date

from sqlalchemy import Boolean, Date, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column

from app.core.base import Base


class DailyActivitySelection(Base):
    __tablename__ = "daily_activity_selections"

    id: Mapped[int] = mapped_column(
        primary_key=True,
        autoincrement=True,
    )

    patient_id: Mapped[int] = mapped_column(
        ForeignKey("patients.id"),
        nullable=False,
    )

    content_id: Mapped[int] = mapped_column(
        ForeignKey("recovery_content.id"),
        nullable=False,
    )

    selected_date: Mapped[date] = mapped_column(
        Date,
        nullable=False,
    )

    skipped: Mapped[bool] = mapped_column(
        Boolean,
        default=False,
        nullable=False,
    )

    completed: Mapped[bool] = mapped_column(
        Boolean,
        default=False,
        nullable=False,
    )