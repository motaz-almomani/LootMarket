from sqlalchemy import Column, String, Text, DateTime
from sqlalchemy.sql import func
from app.data.database import Base
import uuid
from sqlalchemy.dialects.postgresql import UUID

class Category(Base):
    __tablename__ = "categories"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String(100), nullable=False, unique=True)
    slug = Column(String(100), nullable=False, unique=True)
    description = Column(Text)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
