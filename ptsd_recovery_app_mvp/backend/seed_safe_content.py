from app.core.database import SessionLocal
from app.models.content_category import ContentCategory
from app.models.content_trigger_tag import ContentTriggerTag
from app.models.recovery_content import RecoveryContent


SAFE_CONTENT = [
    {
        "title": "Paddington (2014)",
        "category": ContentCategory.MOVIE,
        "instructions": "A gentle, warm story about kindness and belonging.",
        "extra_data": {"year": 2014},
        "trigger_tags": [],
    },
    {
        "title": "My Neighbor Totoro (1988)",
        "category": ContentCategory.MOVIE,
        "instructions": "A calm, whimsical film about childhood wonder and family.",
        "extra_data": {"year": 1988},
        "trigger_tags": [],
    },
    {
        "title": "Kiki's Delivery Service (1989)",
        "category": ContentCategory.MOVIE,
        "instructions": "A soft, encouraging coming-of-age story about finding your footing.",
        "extra_data": {"year": 1989},
        "trigger_tags": [],
    },
    {
        "title": "Julie & Julia (2009)",
        "category": ContentCategory.MOVIE,
        "instructions": "A warm, food-centered story about finding purpose.",
        "extra_data": {"year": 2009},
        "trigger_tags": [],
    },
    {
        "title": "Chef (2014)",
        "category": ContentCategory.MOVIE,
        "instructions": "A heartfelt story about family, food, and starting over.",
        "extra_data": {"year": 2014},
        "trigger_tags": [],
    },
    {
        "title": "Chicken Run (2000)",
        "category": ContentCategory.MOVIE,
        "instructions": "A lighthearted, funny adventure with a hopeful ending.",
        "extra_data": {"year": 2000},
        "trigger_tags": ["mild peril"],
    },
    {
        "title": "Inside Out (2015)",
        "category": ContentCategory.MOVIE,
        "instructions": "A thoughtful story that validates all emotions, including sadness.",
        "extra_data": {"year": 2015},
        "trigger_tags": ["sadness themes"],
    },
    {
        "title": "Soul (2020)",
        "category": ContentCategory.MOVIE,
        "instructions": "A reflective, gently uplifting story about meaning and presence.",
        "extra_data": {"year": 2020},
        "trigger_tags": [],
    },
    {
        "title": "Won't You Be My Neighbor? (2018)",
        "category": ContentCategory.MOVIE,
        "instructions": "A calm documentary about kindness, patience, and Mister Rogers.",
        "extra_data": {"year": 2018},
        "trigger_tags": [],
    },
    {
        "title": "The Secret Life of Walter Mitty (2013)",
        "category": ContentCategory.MOVIE,
        "instructions": "An uplifting story about stepping outside a safe routine, gently.",
        "extra_data": {"year": 2013},
        "trigger_tags": [],
    },
    {
        "title": "Amélie (2001)",
        "category": ContentCategory.MOVIE,
        "instructions": "A whimsical, warm story about small acts of kindness.",
        "extra_data": {"year": 2001},
        "trigger_tags": [],
    },
    {
        "title": "The Peanut Butter Falcon (2019)",
        "category": ContentCategory.MOVIE,
        "instructions": "A warm friendship story about chasing a dream.",
        "extra_data": {"year": 2019},
        "trigger_tags": ["mild peril"],
    },
    {
        "title": "Coco (2017)",
        "category": ContentCategory.MOVIE,
        "instructions": "A colorful, moving story about family, memory, and loss.",
        "extra_data": {"year": 2017},
        "trigger_tags": ["grief", "death"],
    },
    {
        "title": "A Beautiful Day in the Neighborhood (2019)",
        "category": ContentCategory.MOVIE,
        "instructions": "A gentle film about processing anger and pain in healthy ways.",
        "extra_data": {"year": 2019},
        "trigger_tags": ["grief"],
    },
    {
        "title": "Encanto (2021)",
        "category": ContentCategory.MOVIE,
        "instructions": "A colorful story about family pressure, healing, and belonging.",
        "extra_data": {"year": 2021},
        "trigger_tags": ["family conflict"],
    },
    {
        "title": "Weightless — Marconi Union",
        "category": ContentCategory.SONG,
        "instructions": "An ambient instrumental track designed specifically to promote calm.",
        "extra_data": {"artist": "Marconi Union"},
        "trigger_tags": [],
    },
    {
        "title": "Clair de Lune — Claude Debussy",
        "category": ContentCategory.SONG,
        "instructions": "A gentle, well-known instrumental piano piece.",
        "extra_data": {"artist": "Claude Debussy"},
        "trigger_tags": [],
    },
    {
        "title": "Here Comes the Sun — The Beatles",
        "category": ContentCategory.SONG,
        "instructions": "A warm, hopeful, well-known song about better days ahead.",
        "extra_data": {"artist": "The Beatles"},
        "trigger_tags": [],
    },
    {
        "title": "Somewhere Over the Rainbow — Israel Kamakawiwo'ole",
        "category": ContentCategory.SONG,
        "instructions": "A soft, comforting ukulele rendition of a classic.",
        "extra_data": {"artist": "Israel Kamakawiwo'ole"},
        "trigger_tags": [],
    },
    {
        "title": "Fix You — Coldplay",
        "category": ContentCategory.SONG,
        "instructions": "A tender, well-known song about support through hard times.",
        "extra_data": {"artist": "Coldplay"},
        "trigger_tags": ["heartbreak themes"],
    },
    {
        "title": "What a Wonderful World — Louis Armstrong",
        "category": ContentCategory.SONG,
        "instructions": "A gentle, warm classic about appreciating small things.",
        "extra_data": {"artist": "Louis Armstrong"},
        "trigger_tags": [],
    },
    {
        "title": "River Flows in You — Yiruma",
        "category": ContentCategory.SONG,
        "instructions": "A calm, widely loved instrumental piano piece.",
        "extra_data": {"artist": "Yiruma"},
        "trigger_tags": [],
    },
    {
        "title": "Breathe Me — Sia",
        "category": ContentCategory.SONG,
        "instructions": "A gentle, vulnerable song about asking for support.",
        "extra_data": {"artist": "Sia"},
        "trigger_tags": ["sadness themes"],
    },
    {
        "title": "Sunrise — Norah Jones",
        "category": ContentCategory.SONG,
        "instructions": "A soft, easygoing song, good for a calm morning.",
        "extra_data": {"artist": "Norah Jones"},
        "trigger_tags": [],
    },
    {
        "title": "Home — Edward Sharpe & The Magnetic Zeros",
        "category": ContentCategory.SONG,
        "instructions": "A warm, communal, uplifting folk song.",
        "extra_data": {"artist": "Edward Sharpe & The Magnetic Zeros"},
        "trigger_tags": [],
    },
    {
        "title": "The Night We Met — Lord Huron",
        "category": ContentCategory.SONG,
        "instructions": "A reflective, quiet song about looking back on the past.",
        "extra_data": {"artist": "Lord Huron"},
        "trigger_tags": ["heartbreak themes"],
    },
    {
        "title": "Better Days — OneRepublic",
        "category": ContentCategory.SONG,
        "instructions": "An upbeat, hopeful song about brighter times ahead.",
        "extra_data": {"artist": "OneRepublic"},
        "trigger_tags": [],
    },
    {
        "title": "Brave — Sara Bareilles",
        "category": ContentCategory.SONG,
        "instructions": "An energizing, encouraging song about speaking up for yourself.",
        "extra_data": {"artist": "Sara Bareilles"},
        "trigger_tags": [],
    },
    {
        "title": "Three Little Birds — Bob Marley",
        "category": ContentCategory.SONG,
        "instructions": "A gentle, reassuring, widely loved song.",
        "extra_data": {"artist": "Bob Marley"},
        "trigger_tags": [],
    },
    {
        "title": "You've Got a Friend in Me — Randy Newman",
        "category": ContentCategory.SONG,
        "instructions": "A warm, comforting song about steady friendship.",
        "extra_data": {"artist": "Randy Newman"},
        "trigger_tags": [],
    },
]


def seed_safe_content():
    db = SessionLocal()

    try:
        for item in SAFE_CONTENT:
            existing = (
                db.query(RecoveryContent)
                .filter(RecoveryContent.title == item["title"])
                .first()
            )

            if existing:
                print(f"'{item['title']}' already exists, skipping.")
                continue

            content = RecoveryContent(
                title=item["title"],
                category=item["category"],
                instructions=item["instructions"],
                extra_data=item["extra_data"],
            )

            db.add(content)
            db.commit()
            db.refresh(content)

            for label in item["trigger_tags"]:
                tag = ContentTriggerTag(
                    content_id=content.id,
                    label=label,
                )
                db.add(tag)

            db.commit()

            print(f"Created '{item['title']}' ({item['category'].value})")

        print("Safe content seeding complete.")

    finally:
        db.close()


if __name__ == "__main__":
    seed_safe_content()