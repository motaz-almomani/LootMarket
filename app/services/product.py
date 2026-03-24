from sqlalchemy.orm import Session
from uuid import UUID
from app.models.product import Product
from app.schemas.product import ProductCreate, ProductUpdate

class ProductService:
    @staticmethod
    def create_product(db: Session, product_in: ProductCreate, seller_id: int):
        db_product = Product(
            **product_in.dict(),
            seller_id=seller_id
        )
        db.add(db_product)
        db.commit()
        db.refresh(db_product)
        return db_product

    @staticmethod
    def get_products(db: Session, skip: int = 0, limit: int = 100):
        return db.query(Product).filter(Product.is_available == True).offset(skip).limit(limit).all()

    @staticmethod
    def get_product(db: Session, product_id: UUID):
        return db.query(Product).filter(Product.id == product_id).first()
