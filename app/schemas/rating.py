from pydantic import BaseModel, Field
from uuid import UUID
from datetime import datetime
from typing import Optional, List

class ReviewBase(BaseModel):
    order_id: UUID
    product_id: UUID
    rating: int = Field(..., ge=1, le=5)
    comment: Optional[str] = None

class ReviewCreate(ReviewBase):
    pass

class ReviewOut(ReviewBase):
    id: UUID
    user_id: UUID
    created_at: datetime

    class Config:
        from_attributes = True

class SellerRatingBase(BaseModel):
    order_id: UUID
    seller_id: UUID
    rating: int = Field(..., ge=1, le=5)
    comment: Optional[str] = None

class SellerRatingCreate(SellerRatingBase):
    pass

class SellerRatingOut(SellerRatingBase):
    id: UUID
    buyer_id: UUID
    created_at: datetime

    class Config:
        from_attributes = True

class RatingSummary(BaseModel):
    average_rating: float
    total_reviews: int
    reviews: Optional[List[ReviewOut]] = None
