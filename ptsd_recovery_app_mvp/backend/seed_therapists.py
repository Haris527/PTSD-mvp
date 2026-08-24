from app.core.database import SessionLocal
from app.core.security import hash_password
from app.models.role import UserRole
from app.models.therapist import Therapist
from app.models.user import User


TEST_PASSWORD = "TherapistTest123"

THERAPISTS = [
    {
        "first_name": "Sarah",
        "last_name": "Bennett",
        "email": "sarah.bennett@example.com",
        "specialty": "Trauma-Focused CBT",
        "bio": (
            "Specializes in helping clients process traumatic memories "
            "using structured, evidence-based cognitive behavioral "
            "techniques."
        ),
    },
    {
        "first_name": "David",
        "last_name": "Okafor",
        "email": "david.okafor@example.com",
        "specialty": "EMDR Therapy",
        "bio": (
            "Uses Eye Movement Desensitization and Reprocessing to help "
            "clients work through distressing memories at their own pace."
        ),
    },
    {
        "first_name": "Maria",
        "last_name": "Torres",
        "email": "maria.torres@example.com",
        "specialty": "Somatic Experiencing",
        "bio": (
            "Focuses on the mind-body connection, helping clients release "
            "stored tension and regulate their nervous system."
        ),
    },
    {
        "first_name": "James",
        "last_name": "Whitfield",
        "email": "james.whitfield@example.com",
        "specialty": "Group Therapy for Veterans",
        "bio": (
            "Facilitates peer support groups and individual sessions "
            "focused on service-related trauma and reintegration."
        ),
    },
    {
        "first_name": "Aisha",
        "last_name": "Rahman",
        "email": "aisha.rahman@example.com",
        "specialty": "Trauma-Informed Mindfulness",
        "bio": (
            "Combines mindfulness-based practices with trauma-informed "
            "care to support emotional regulation and grounding."
        ),
    },
]


def seed_therapists():
    db = SessionLocal()

    try:
        for data in THERAPISTS:
            existing_user = (
                db.query(User)
                .filter(User.email == data["email"])
                .first()
            )

            if existing_user:
                print(f"'{data['email']}' already exists, skipping.")
                continue

            user = User(
                first_name=data["first_name"],
                last_name=data["last_name"],
                email=data["email"],
                password_hash=hash_password(TEST_PASSWORD),
                role=UserRole.THERAPIST,
            )

            db.add(user)
            db.commit()
            db.refresh(user)

            therapist = Therapist(
                user_id=user.id,
                specialty=data["specialty"],
                bio=data["bio"],
            )

            db.add(therapist)
            db.commit()

            print(
                f"Created therapist {data['first_name']} "
                f"{data['last_name']} ({data['email']})"
            )

        print(f"Therapist seeding complete. Test password for all: {TEST_PASSWORD}")

    finally:
        db.close()


if __name__ == "__main__":
    seed_therapists()