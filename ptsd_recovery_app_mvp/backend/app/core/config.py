import os

from dotenv import load_dotenv


load_dotenv()


DATABASE_URL = os.getenv("DATABASE_URL")

if not DATABASE_URL:
    raise ValueError("DATABASE_URL is not set")


JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY")

if not JWT_SECRET_KEY:
    raise ValueError("JWT_SECRET_KEY is not set")


JWT_ALGORITHM = os.getenv(
    "JWT_ALGORITHM",
    "HS256",
)


JWT_ACCESS_TOKEN_EXPIRE_MINUTES = int(
    os.getenv(
        "JWT_ACCESS_TOKEN_EXPIRE_MINUTES",
        "60",
    )
)


SMTP_EMAIL = os.getenv("SMTP_EMAIL")

if not SMTP_EMAIL:
    raise ValueError("SMTP_EMAIL is not set")


SMTP_APP_PASSWORD = os.getenv("SMTP_APP_PASSWORD")

if not SMTP_APP_PASSWORD:
    raise ValueError("SMTP_APP_PASSWORD is not set")


RESET_CODE_EXPIRE_MINUTES = int(
    os.getenv(
        "RESET_CODE_EXPIRE_MINUTES",
        "15",
    )
)