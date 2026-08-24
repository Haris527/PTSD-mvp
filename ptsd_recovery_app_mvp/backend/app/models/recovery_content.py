from typing import Optional

from sqlalchemy import JSON, Enum, String
from sqlalchemy.orm import Mapped, mapped_column

from app.core.base import Base
from app.models.content_category import ContentCategory


class RecoveryContent(Base):
    __tablename__ = "recovery_content"

    id: Mapped[int] = mapped_column(
        primary_key=True,
        autoincrement=True,
    )

    title: Mapped[str] = mapped_column(
        String(150),
        nullable=False,
    )

    category: Mapped[ContentCategory] = mapped_column(
        Enum(ContentCategory),
        nullable=False,
    )

    instructions: Mapped[str] = mapped_column(
        String(1000),
        nullable=False,
    )

    extra_data: Mapped[Optional[dict]] = mapped_column(
        JSON,
        nullable=True,
    )