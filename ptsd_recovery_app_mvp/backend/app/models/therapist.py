from typing import Optional

from sqlalchemy import ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column

from app.core.base import Base


class Therapist(Base):
    __tablename__ = "therapists"

    id: Mapped[int] = mapped_column(
        primary_key=True,
        autoincrement=True,
    )

    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id"),
        unique=True,
        nullable=False,
    )

    specialty: Mapped[Optional[str]] = mapped_column(
        String(150),
        nullable=True,
    )

    bio: Mapped[Optional[str]] = mapped_column(
        String(1000),
        nullable=True,
    )