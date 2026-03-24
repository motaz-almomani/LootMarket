from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.api.deps import get_db, get_current_active_admin
from app.schemas.category import CategoryCreate, CategoryOut
from app.services.category import CategoryService

router = APIRouter()

@router.post("/", response_model=CategoryOut, dependencies=[Depends(get_current_active_admin)])
def create_category(category_in: CategoryCreate, db: Session = Depends(get_db)):
    return CategoryService.create_category(db, category_in)

@router.get("/", response_model=List[CategoryOut])
def get_categories(db: Session = Depends(get_db)):
    return CategoryService.get_categories(db)
