from app.core.base import Base
from app.core.database import engine
from app.models.user import User


Base.metadata.drop_all(bind=engine)
Base.metadata.create_all(bind=engine)

print("Database tables dropped and recreated successfully.")