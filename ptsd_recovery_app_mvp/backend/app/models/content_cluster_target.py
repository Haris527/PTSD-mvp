from sqlalchemy import ForeignKey
from sqlalchemy.orm import Mapped, mapped_column

from app.core.base import Base


class ContentClusterTarget(Base):
    __tablename__ = "content_cluster_targets"

    id: Mapped[int] = mapped_column(
        primary_key=True,
        autoincrement=True,
    )

    content_id: Mapped[int] = mapped_column(
        ForeignKey("recovery_content.id"),
        nullable=False,
    )

    cluster_id: Mapped[int] = mapped_column(
        ForeignKey("ptsd_clusters.id"),
        nullable=False,
    )