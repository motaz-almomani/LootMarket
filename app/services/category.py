from sqlalchemy.orm import Session
from app.models.category import Category
from app.schemas.category import CategoryCreate

class CategoryService:
    @staticmethod
    def create_category(db: Session, category_in: CategoryCreate):
        db_category = Category(**category_in.dict())
        db.add(db_category)
        db.commit()
        db.refresh(db_category)
        return db_category

    @staticmethod
    def get_categories(db: Session):
        return db.query(Category).all()
