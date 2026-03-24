from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from uuid import UUID
from app.api.deps import get_db, get_current_user
from app.schemas.order import OrderCreate, OrderOut, TradeMessageCreate, TradeMessageOut
from app.services.order import OrderService

router = APIRouter()

@router.post("/", response_model=OrderOut)
def create_order(
    order_in: OrderCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    return OrderService.create_order(db, order_in.product_id, current_user.id)

@router.post("/rooms/{room_id}/messages", response_model=TradeMessageOut)
def send_message(
    room_id: UUID,
    message_in: TradeMessageCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    return OrderService.send_message(
        db,
        room_id,
        current_user.id,
        message_in.message
    )
