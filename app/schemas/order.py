from pydantic import BaseModel
from typing import List, Optional
from decimal import Decimal
from uuid import UUID
from datetime import datetime
from app.models.models import OrderStatus

class OrderBase(BaseModel):
    total_amount: Decimal
    status: OrderStatus = OrderStatus.PENDING

class OrderCreate(BaseModel):
    product_id: UUID

class OrderOut(OrderBase):
    id: UUID
    buyer_id: UUID
    created_at: datetime

    class Config:
        from_attributes = True

class TradeMessageBase(BaseModel):
    message: str

class TradeMessageCreate(TradeMessageBase):
    pass

class TradeMessageOut(TradeMessageBase):
    id: UUID
    sender_id: UUID
    is_system_msg: bool
    created_at: datetime

    class Config:
        from_attributes = True

class TradeRoomOut(BaseModel):
    id: UUID
    order_id: UUID
    buyer_id: UUID
    seller_id: UUID
    is_disputed: bool
    created_at: datetime

    class Config:
        from_attributes = True
