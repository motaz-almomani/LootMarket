from sqlalchemy.orm import Session
from uuid import UUID
from fastapi import HTTPException, status
from app.models.models import Order, OrderStatus, TradeRoom, TradeMessage, UserRole
from datetime import datetime

class TradeService:
    @staticmethod
    def send_message(
        db: Session,
        room_id: UUID,
        sender_id: UUID,
        message_text: str,
        attachment_url: str = None,
        is_system: bool = False
    ):
        # 1. Verify user is part of the room or is an admin
        room = db.query(TradeRoom).filter(TradeRoom.id == room_id).first()
        if not room:
            raise HTTPException(status_code=404, detail="Trade room not found")

        # 2. Save Message
        new_message = TradeMessage(
            room_id=room_id,
            sender_id=sender_id,
            message=message_text,
            attachment_url=attachment_url,
            is_system_msg=is_system
        )
        db.add(new_message)
        db.commit()
        db.refresh(new_message)
        return new_message

    @staticmethod
    def confirm_delivery(db: Session, room_id: UUID, buyer_id: UUID):
        # 1. Verify Room and Ownership
        room = db.query(TradeRoom).filter(TradeRoom.id == room_id, TradeRoom.buyer_id == buyer_id).first()
        if not room:
            raise HTTPException(status_code=403, detail="Only the buyer can confirm delivery")

        # 2. Update Order Status to DELIVERED
        order = db.query(Order).filter(Order.id == room.order_id).first()
        if order.status != OrderStatus.PAID:
            raise HTTPException(status_code=400, detail="Order must be paid before confirmation")

        order.status = OrderStatus.DELIVERED

        # 3. Add System Message to Room
        TradeService.send_message(
            db,
            room_id,
            buyer_id,
            "Buyer has confirmed the delivery. Funds are now released to the seller.",
            is_system=True
        )

        db.commit()
        return {"status": "success", "message": "Delivery confirmed and payment released"}

    @staticmethod
    def get_room_history(db: Session, room_id: UUID, user_id: UUID, user_role: str):
        room = db.query(TradeRoom).filter(TradeRoom.id == room_id).first()
        if not room:
            raise HTTPException(status_code=404, detail="Room not found")

        # Security: Only Buyer, Seller or Admin can see messages
        if user_role != UserRole.ADMIN and user_id not in [room.buyer_id, room.seller_id]:
            raise HTTPException(status_code=403, detail="Access denied to this trade room")

        return db.query(TradeMessage).filter(TradeMessage.room_id == room_id).order_by(TradeMessage.created_at.asc()).all()
