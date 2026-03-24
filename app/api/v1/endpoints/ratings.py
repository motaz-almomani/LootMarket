from typing import Dict, Any
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func, cast, Numeric
from uuid import UUID
from app.api.deps import get_db, get_current_user
from app.models.models import User, Order, OrderStatus
from app.models.rating import Review, SellerRating
from app.schemas.rating import ReviewCreate, ReviewOut, SellerRatingCreate, SellerRatingOut, RatingSummary

router = APIRouter()

@router.get("/products/{product_id}/summary", response_model=RatingSummary)
def get_product_rating_summary(product_id: UUID, db: Session = Depends(get_db)):
    # حساب المتوسط بدقة منزلتين عشريتين
    # Formula: ROUND(AVG(rating), 2)
    summary = db.query(
        func.round(cast(func.avg(Review.rating), Numeric), 2).label("average"),
        func.count(Review.id).label("count")
    ).filter(Review.product_id == product_id).first()

    return {
        "average_rating": float(summary.average or 0.00),
        "total_reviews": int(summary.count or 0)
    }

@router.get("/seller/{seller_id}/summary", response_model=RatingSummary)
def get_seller_rating_summary(seller_id: UUID, db: Session = Depends(get_db)):
    # حساب متوسط تقييم البائع تلقائياً عند الطلب
    summary = db.query(
        func.round(cast(func.avg(SellerRating.rating), Numeric), 2).label("average"),
        func.count(SellerRating.id).label("count")
    ).filter(SellerRating.seller_id == seller_id).first()

    return {
        "average_rating": float(summary.average or 0.00),
        "total_reviews": int(summary.count or 0)
    }

@router.post("/reviews/create", response_model=ReviewOut)
def create_review(
    review_in: ReviewCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # التحقق من أن المشتري هو صاحب الطلب وأن الطلب مكتمل
    order = db.query(Order).filter(
        Order.id == review_in.order_id,
        Order.buyer_id == current_user.id,
        Order.status == OrderStatus.COMPLETED
    ).first()

    if not order:
        raise HTTPException(status_code=400, detail="Invalid order or order not completed")

    # منع التكرار
    existing = db.query(Review).filter(Review.order_id == review_in.order_id).first()
    if existing:
        raise HTTPException(status_code=400, detail="Review already exists for this order")

    new_review = Review(**review_in.dict(), user_id=current_user.id)
    db.add(new_review)
    db.commit()
    db.refresh(new_review)
    return new_review

@router.post("/seller-rating/create", response_model=SellerRatingOut)
def create_seller_rating(
    rating_in: SellerRatingCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    order = db.query(Order).filter(
        Order.id == rating_in.order_id,
        Order.buyer_id == current_user.id,
        Order.status == OrderStatus.COMPLETED
    ).first()

    if not order:
        raise HTTPException(status_code=400, detail="Invalid order or order not completed")

    new_rating = SellerRating(**rating_in.dict(), buyer_id=current_user.id)
    db.add(new_rating)
    db.commit()
    db.refresh(new_rating)
    return new_rating
