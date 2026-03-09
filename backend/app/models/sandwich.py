from datetime import datetime, timezone

from sqlalchemy import Column, DateTime, Float, ForeignKey, Integer, String, Text
from sqlalchemy.orm import relationship

from app.core.database import Base


class Sandwich(Base):
    __tablename__ = "sandwiches"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    title = Column(String(200), nullable=False)
    description = Column(Text, nullable=True)
    ingredients = Column(Text, nullable=False)  # JSON-encoded list
    location_name = Column(String(255), nullable=True)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        index=True,
    )

    user = relationship("User", back_populates="sandwiches")
    photos = relationship(
        "SandwichPhoto", back_populates="sandwich", cascade="all, delete-orphan"
    )
    likes = relationship(
        "Like", back_populates="sandwich", cascade="all, delete-orphan"
    )


class SandwichPhoto(Base):
    __tablename__ = "sandwich_photos"

    id = Column(Integer, primary_key=True, index=True)
    sandwich_id = Column(
        Integer, ForeignKey("sandwiches.id"), nullable=False, index=True
    )
    photo_key = Column(String(255), nullable=False)
    sort_order = Column(Integer, default=0)

    sandwich = relationship("Sandwich", back_populates="photos")


class Like(Base):
    __tablename__ = "likes"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    sandwich_id = Column(
        Integer, ForeignKey("sandwiches.id"), nullable=False, index=True
    )
    created_at = Column(
        DateTime(timezone=True), default=lambda: datetime.now(timezone.utc)
    )

    sandwich = relationship("Sandwich", back_populates="likes")
    user = relationship("User")
