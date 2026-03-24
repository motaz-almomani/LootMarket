from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from uuid import UUID
from app.api.deps import get_db, get_current_active_admin
from app.models.models import User, Product, Order
from app.models.trade import TradeRoom, TradeStatus, TradeMessage
from app.schemas.user import UserOut
from app.schemas.product import ProductOut
from app.schemas.trade import TradeRoomOut

router = APIRouter()

# --- User Management ---

@router.get("/users", response_model=List[UserOut])
def list_all_users(
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_active_admin)
):
    """Get list of all registered users."""
    return db.query(User).all()

@router.patch("/users/{user_id}/status")
def toggle_user_status(
    user_id: UUID,
    is_active: bool,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_active_admin)
):
    """Activate or deactivate a user account."""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    user.is_active = is_active
    db.commit()
    return {"message": f"User status updated to {'active' if is_active else 'inactive'}"}

# --- Product Management ---

@router.get("/products", response_model=List[ProductOut])
def list_all_products(
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_active_admin)
):
    """Monitor all products in the marketplace."""
    return db.query(Product).all()

# --- Dispute Resolution ---

@router.get("/disputes", response_model=List[TradeRoomOut])
def list_disputed_rooms(
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_active_admin)
):
    """List all trade rooms that are currently in dispute."""
    return db.query(TradeRoom).filter(TradeRoom.status == TradeStatus.DISPUTED).all()

@router.post("/disputes/{room_id}/resolve")
def resolve_dispute(
    room_id: UUID,
    final_status: TradeStatus, # e.g., COMPLETED or CANCELLED
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_active_admin)
):
    """Force close a dispute and set the final outcome."""
    room = db.query(TradeRoom).filter(TradeRoom.id == room_id).first()
    if not room:
        raise HTTPException(status_code=404, detail="Room not found")

    room.status = final_status

    # System message to document admin intervention
    system_msg = TradeMessage(
        room_id=room_id,
        message=f"Admin Intervention: Dispute resolved as {final_status}.",
        is_system_msg=True
    )
    db.add(system_msg)
    db.commit()
    return {"message": "Dispute resolved successfully"}
