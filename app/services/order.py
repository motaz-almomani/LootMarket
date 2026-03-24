from sqlalchemy.orm import Session
from uuid import UUID
from fastapi import HTTPException, status
from app.models.product import Product
from app.models.order import Order, OrderStatus
from app.models.trade import TradeRoom, TradeMessage

class OrderService:
    @staticmethod
    def create_order(db: Session, product_id: UUID, buyer_id: int):
        product = db.query(Product).filter(Product.id == product_id).first()
        if not product or not product.is_available:
            raise HTTPException(status_code=404, detail="Product not available")

        if product.seller_id == buyer_id:
            raise HTTPException(status_code=400, detail="You cannot buy your own product")

        # 1. Create Order
        new_order = Order(
            buyer_id=buyer_id,
            total_amount=product.price,
            status=OrderStatus.PENDING
        )
        db.add(new_order)
        db.flush() # Get order ID before commit

        # 2. Create Trade Room
        new_room = TradeRoom(
            order_id=new_order.id,
            buyer_id=buyer_id,
            seller_id=product.seller_id
        )
        db.add(new_room)

        # 3. Add initial system message
        system_msg = TradeMessage(
            room_id=new_room.id,
            sender_id=buyer_id, # Or a system user ID
            message=f"Order created for {product.title}. Waiting for payment.",
            is_system_msg=True
        )
        db.add(system_msg)

        db.commit()
        db.refresh(new_order)
        return new_order

    @staticmethod
    def send_message(db: Session, room_id: UUID, sender_id: int, message: str):
        room = db.query(TradeRoom).filter(TradeRoom.id == room_id).first()
        if not room:
            raise HTTPException(status_code=404, detail="Trade room not found")

        if sender_id not in [room.buyer_id, room.seller_id]:
             # Admin check could be added here
             raise HTTPException(status_code=403, detail="Not a participant in this trade")

        new_msg = TradeMessage(
            room_id=room_id,
            sender_id=sender_id,
            message=message
        )
        db.add(new_msg)
        db.commit()
        db.refresh(new_msg)
        return new_msg
