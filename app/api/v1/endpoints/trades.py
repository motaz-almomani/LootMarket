import json
from typing import List, Dict
from fastapi import APIRouter, WebSocket, WebSocketDisconnect, Depends, status, Query
from sqlalchemy.orm import Session
from uuid import UUID
from jose import jwt, JWTError

from app.core.config import settings
from app.data.database import get_db
from app.models.models import User
from app.models.trade import TradeRoom, TradeMessage, TradeParticipant, MessageType
from app.schemas.trade import TradeMessageOut

router = APIRouter()

# --- Connection Manager ---

class ConnectionManager:
    def __init__(self):
        # Dictionary to store active connections: {room_id: [list_of_websockets]}
        self.active_connections: Dict[UUID, List[WebSocket]] = {}

    async def connect(self, websocket: WebSocket, room_id: UUID):
        await websocket.accept()
        if room_id not in self.active_connections:
            self.active_connections[room_id] = []
        self.active_connections[room_id].append(websocket)

    def disconnect(self, websocket: WebSocket, room_id: UUID):
        if room_id in self.active_connections:
            self.active_connections[room_id].remove(websocket)
            if not self.active_connections[room_id]:
                del self.active_connections[room_id]

    async def broadcast_to_room(self, room_id: UUID, message: dict):
        if room_id in self.active_connections:
            for connection in self.active_connections[room_id]:
                await connection.send_json(message)

manager = ConnectionManager()

# --- WebSocket Helper Functions ---

def get_token_user(db: Session, token: str) -> User:
    """Validate JWT token and return User object."""
    try:
        payload = jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
        email: str = payload.get("sub")
        if email is None:
            return None
        user = db.query(User).filter(User.email == email).first()
        return user
    except JWTError:
        return None

# --- WebSocket Endpoint ---

@router.websocket("/ws/trade-room/{room_id}")
async def trade_room_websocket(
    websocket: WebSocket,
    room_id: UUID,
    token: str = Query(...),
    db: Session = Depends(get_db)
):
    # 1. Authenticate user via token
    user = get_token_user(db, token)
    if not user:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return

    # 2. Check if room exists and user is a participant
    room = db.query(TradeRoom).filter(TradeRoom.id == room_id).first()
    if not room:
        await websocket.close(code=status.WS_1003_UNSUPPORTED_DATA)
        return

    is_participant = db.query(TradeParticipant).filter(
        TradeParticipant.room_id == room_id,
        TradeParticipant.user_id == user.id
    ).first()

    if not is_participant and user.role != "admin":
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return

    # 3. Accept connection and add to manager
    await manager.connect(websocket, room_id)

    try:
        while True:
            # Receive message from client
            data = await websocket.receive_text()
            message_data = json.loads(data)

            # 4. Save message to database
            new_msg = TradeMessage(
                room_id=room_id,
                sender_id=user.id,
                message=message_data.get("message"),
                message_type=MessageType.TEXT
            )
            db.add(new_msg)
            db.commit()
            db.refresh(new_msg)

            # 5. Broadcast message to all room participants
            broadcast_data = {
                "id": str(new_msg.id),
                "sender_id": str(user.id),
                "message": new_msg.message,
                "message_type": new_msg.message_type,
                "created_at": new_msg.created_at.isoformat(),
                "sender_name": user.full_name
            }
            await manager.broadcast_to_room(room_id, broadcast_data)

    except WebSocketDisconnect:
        manager.disconnect(websocket, room_id)
    except Exception as e:
        print(f"Error in websocket: {e}")
        manager.disconnect(websocket, room_id)
