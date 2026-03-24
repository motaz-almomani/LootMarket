from fastapi import FastAPI
from app.api.v1.api import api_router
from app.core.config import settings
from app.data.database import engine, Base

# Create tables in DB
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title=settings.PROJECT_NAME,
    openapi_url=f"{settings.API_V1_STR}/openapi.json"
)

app.include_router(api_router, prefix=settings.API_V1_STR)

@app.get("/")
def root():
    return {"message": "Welcome to LootMarket API"}
