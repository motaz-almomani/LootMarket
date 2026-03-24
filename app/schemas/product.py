from pydantic import BaseModel
from typing import Optional, Any, List
from decimal import Decimal
from uuid import UUID
from datetime import datetime
from app.models.models import ProductType

class ProductBase(BaseModel):
    title: str
    description: Optional[str] = None
    price: Decimal
    stock_quantity: int = 1
    type: ProductType
    category_id: UUID
    metadata_json: Optional[Any] = None

class ProductCreate(ProductBase):
    pass

class ProductUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    price: Optional[Decimal] = None
    stock_quantity: Optional[int] = None
    is_available: Optional[bool] = None

class ProductOut(ProductBase):
    id: UUID
    seller_id: UUID
    is_available: bool
    created_at: datetime

    class Config:
        from_attributes = True
