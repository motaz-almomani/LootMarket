from fastapi import APIRouter
from app.api.v1.endpoints import auth, users, products, orders, trades, ratings, admin

api_router = APIRouter()

api_router.include_router(auth.router, prefix="/auth", tags=["Authentication"])
api_router.include_router(users.router, prefix="/users", tags=["Users"])
api_router.include_router(products.router, prefix="/products", tags=["Products"])
api_router.include_router(orders.router, prefix="/orders", tags=["Orders"])
api_router.include_router(trades.router, prefix="/trades", tags=["Trade Rooms"])
api_router.include_router(ratings.router, prefix="/ratings", tags=["Ratings & Reviews"])
api_router.include_router(admin.router, prefix="/admin", tags=["Admin Operations"])
