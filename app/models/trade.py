import enum
import uuid
from sqlalchemy import Column, String, Text, ForeignKey, Enum, DateTime
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.data.database import Base

# --- Enums ---

class TradeStatus(str, enum.Enum):
    WAITING_SELLER = "waiting_seller"
    PRODUCT_SENT = "product_sent"
    BUYER_TESTING = "buyer_testing"
    COMPLETED = "completed"
    DISPUTED = "disputed"
    CANCELLED = "cancelled"

class MessageType(str, enum.Enum):
    TEXT = "text"
    IMAGE = "image"
    SYSTEM = "system"

class ParticipantRole(str, enum.Enum):
    BUYER = "buyer"
    SELLER = "seller"
    ADMIN = "admin"

# --- Models ---

class TradeRoom(Base):
    __tablename__ = "trade_rooms"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    order_id = Column(UUID(as_uuid=True), ForeignKey("orders.id", ondelete="CASCADE"), unique=True, nullable=False)
    buyer_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    seller_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    status = Column(Enum(TradeStatus), default=TradeStatus.WAITING_SELLER)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    closed_at = Column(DateTime(timezone=True), nullable=True)

    # Relationships
    messages = relationship("TradeMessage", back_populates="room", cascade="all, delete-orphan")
    participants = relationship("TradeParticipant", back_populates="room", cascade="all, delete-orphan")
    order = relationship("Order", back_populates="trade_room")

class TradeParticipant(Base):
    __tablename__ = "trade_participants"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    room_id = Column(UUID(as_uuid=True), ForeignKey("trade_rooms.id", ondelete="CASCADE"), nullable=False)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    role = Column(Enum(ParticipantRole), nullable=False)

    # Relationships
    room = relationship("TradeRoom", back_populates="participants")
    user = relationship("User")

class TradeMessage(Base):
    __tablename__ = "trade_messages"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    room_id = Column(UUID(as_uuid=True), ForeignKey("trade_rooms.id", ondelete="CASCADE"), nullable=False)
    sender_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    message = Column(Text, nullable=False)
    message_type = Column(Enum(MessageType), default=MessageType.TEXT)
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # Relationships
    room = relationship("TradeRoom", back_populates="messages")
    sender = relationship("User")
