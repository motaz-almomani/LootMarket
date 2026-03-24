from pydantic import BaseModel
from uuid import UUID
from datetime import datetime
from typing import Optional, List
from app.models.trade import TradeStatus, MessageType, ParticipantRole

class TradeMessageBase(BaseModel):
    message: str
    message_type: MessageType = MessageType.TEXT

class TradeMessageCreate(TradeMessageBase):
    pass

class TradeMessageOut(TradeMessageBase):
    id: UUID
    sender_id: Optional[UUID] = None
    created_at: datetime

    class Config:
        from_attributes = True

class TradeRoomBase(BaseModel):
    order_id: UUID
    buyer_id: UUID
    seller_id: UUID

class TradeRoomCreate(TradeRoomBase):
    pass

class TradeRoomOut(TradeRoomBase):
    id: UUID
    status: TradeStatus
    created_at: datetime
    closed_at: Optional[datetime] = None

    class Config:
        from_attributes = True

class TradeParticipantOut(BaseModel):
    user_id: UUID
    role: ParticipantRole

    class Config:
        from_attributes = True
