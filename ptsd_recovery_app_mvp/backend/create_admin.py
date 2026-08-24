from getpass import getpass

from app.core.database import SessionLocal
from app.core.security import hash_password
from app.models.role import UserRole
from app.models.user import User


def create_admin():
    db = SessionLocal()

    try:
        first_name = input("Admin first name: ").strip()
        last_name = input("Admin last name: ").strip()
        email = input("Admin email: ").strip().lower()
        password = getpass("Admin password: ")

        existing_user = (
            db.query(User)
            .filter(User.email == email)
            .first()
        )

        if existing_user:
            print("A user with this email already exists.")
            return

        admin = User(
            first_name=first_name,
            last_name=last_name,
            email=email,
            password_hash=hash_password(password),
            role=UserRole.ADMIN,
            is_active=True,
        )

        db.add(admin)
        db.commit()
        db.refresh(admin)

        print(f"Admin account created successfully. ID: {admin.id}")

    finally:
        db.close()


if __name__ == "__main__":
    create_admin()