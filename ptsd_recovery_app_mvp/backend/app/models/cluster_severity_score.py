from sqlalchemy import ForeignKey, Integer
from sqlalchemy.orm import Mapped, mapped_column

from app.core.base import Base


class ClusterSeverityScore(Base):
    __tablename__ = "cluster_severity_scores"

    id: Mapped[int] = mapped_column(
        primary_key=True,
        autoincrement=True,
    )

    assessment_id: Mapped[int] = mapped_column(
        ForeignKey("ptsd_assessments.id"),
        nullable=False,
    )

    cluster_id: Mapped[int] = mapped_column(
        ForeignKey("ptsd_clusters.id"),
        nullable=False,
    )

    score: Mapped[int] = mapped_column(
        Integer,
        nullable=False,
    )