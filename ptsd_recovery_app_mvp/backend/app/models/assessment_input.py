from sqlalchemy import JSON, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column

from app.core.base import Base


class AssessmentInput(Base):
    __tablename__ = "assessment_inputs"

    id: Mapped[int] = mapped_column(
        primary_key=True,
        autoincrement=True,
    )

    assessment_id: Mapped[int] = mapped_column(
        ForeignKey("ptsd_assessments.id"),
        unique=True,
        nullable=False,
    )

    answers: Mapped[dict] = mapped_column(
        JSON,
        nullable=False,
    )