import enum
import uuid
from sqlalchemy import Column, String, Text, Numeric, Integer, Boolean, ForeignKey, Enum, DateTime
from sqlalchemy.dialects.postgresql import UUID, JSONB
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.data.database import Base

class ProductType(str, enum.Enum):
    DIGITAL = "digital"
    PHYSICAL = "physical"

class Product(Base):
    __tablename__ = "products"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    seller_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    category_id = Column(UUID(as_uuid=True), ForeignKey("categories.id"), nullable=False)
    title = Column(String(255), nullable=False)
    description = Column(Text)
    price = Column(Numeric(12, 2), nullable=False)
    stock_quantity = Column(Integer, default=1)
    type = Column(Enum(ProductType), nullable=False)
    metadata_json = Column(JSONB)  # For digital keys or physical dimensions
    is_available = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    seller = relationship("User", backref="products")
    category = relationship("Category", backref="products")
