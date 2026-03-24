import uuid
from sqlalchemy import Column, Text, Integer, ForeignKey, DateTime, CheckConstraint
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.data.database import Base

class Review(Base):
    """
    Model for product reviews.
    Ensures that a review is tied to a specific order to verify purchase.
    """
    __tablename__ = "reviews"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    order_id = Column(UUID(as_uuid=True), ForeignKey("orders.id", ondelete="CASCADE"), unique=True, nullable=False)
    product_id = Column(UUID(as_uuid=True), ForeignKey("products.id", ondelete="CASCADE"), nullable=False)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    rating = Column(Integer, nullable=False)
    comment = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # Constraints: Rating must be between 1 and 5
    __table_args__ = (
        CheckConstraint('rating >= 1 AND rating <= 5', name='check_product_rating_range'),
    )

    # Relationships
    order = relationship("Order", backref="product_review")
    product = relationship("Product", backref="all_reviews")
    user = relationship("User", backref="my_product_reviews")


class SellerRating(Base):
    """
    Model for rating the seller's service.
    Allows buyers to rate the seller they interacted with.
    """
    __tablename__ = "seller_ratings"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    order_id = Column(UUID(as_uuid=True), ForeignKey("orders.id", ondelete="CASCADE"), unique=True, nullable=False)
    seller_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    buyer_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    rating = Column(Integer, nullable=False)
    comment = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # Constraints: Rating must be between 1 and 5
    __table_args__ = (
        CheckConstraint('rating >= 1 AND rating <= 5', name='check_seller_rating_range'),
    )

    # Relationships
    order = relationship("Order", backref="seller_rating")
    seller = relationship("User", foreign_keys=[seller_id], backref="received_ratings")
    buyer = relationship("User", foreign_keys=[buyer_id], backref="given_seller_ratings")
