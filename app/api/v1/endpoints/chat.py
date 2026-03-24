from fastapi import APIRouter, WebSocket, WebSocketDisconnect, Depends
from typing import List, Dict
from uuid import UUID
from sqlalchemy.orm import Session
from app.data.database import get_db
from app.models.trade import TradeMessage

router = APIRouter()

# Simple Connection Manager for WebSockets
class ConnectionManager:
    def __init__(self):
        # Room ID -> List of active WebSockets
        self.active_connections: Dict[UUID, List[WebSocket]] = {}

    async def connect(self, websocket: WebSocket, room_id: UUID):
        await websocket.accept()
        if room_id not in self.active_connections:
            self.active_connections[room_id] = []
        self.active_connections[room_id].append(websocket)

    def disconnect(self, websocket: WebSocket, room_id: UUID):
        if room_id in self.active_connections:
            self.active_connections[room_id].remove(websocket)

    async def broadcast(self, message: str, room_id: UUID):
        if room_id in self.active_connections:
            for connection in self.active_connections[room_id]:
                await connection.send_text(message)

manager = ConnectionManager()

@router.websocket("/ws/trade/{room_id}")
async def websocket_endpoint(websocket: WebSocket, room_id: UUID, db: Session = Depends(get_db)):
    await manager.connect(websocket, room_id)
    try:
        while True:
            # Receive message from user
            data = await websocket.receive_text()

            # Broadcast to everyone in the room
            await manager.broadcast(data, room_id)
    except WebSocketDisconnect:
        manager.disconnect(websocket, room_id)
