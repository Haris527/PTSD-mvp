from app.core.database import SessionLocal
from app.models.content_category import ContentCategory
from app.models.content_cluster_target import ContentClusterTarget
from app.models.ptsd_cluster import PTSDCluster
from app.models.recovery_content import RecoveryContent


ACTIVITIES = [
    {
        "title": "Box Breathing",
        "category": ContentCategory.BREATHING,
        "instructions": "Sit comfortably. Inhale through your nose for 4 seconds, hold for 4 seconds, exhale through your mouth for 4 seconds, then hold for 4 seconds before your next breath. Repeat for 4 rounds.",
        "extra_data": {
            "pattern": {"inhale": 4, "hold": 4, "exhale": 4, "hold_after_exhale": 4},
            "rounds": 4,
        },
        "cluster_code": "E",
    },
    {
        "title": "4-7-8 Breathing",
        "category": ContentCategory.BREATHING,
        "instructions": "Inhale quietly through your nose for 4 seconds. Hold your breath for 7 seconds. Exhale completely through your mouth for 8 seconds. Repeat for 4 rounds.",
        "extra_data": {
            "pattern": {"inhale": 4, "hold": 7, "exhale": 8, "hold_after_exhale": 0},
            "rounds": 4,
        },
        "cluster_code": "E",
    },
    {
        "title": "Physiological Sigh",
        "category": ContentCategory.BREATHING,
        "instructions": "Take a deep inhale through your nose, then a second short sharp inhale on top of it. Slowly exhale all the air out through your mouth. Repeat 3 times.",
        "extra_data": {
            "pattern": {"inhale": 3, "hold": 0, "exhale": 6, "hold_after_exhale": 0},
            "rounds": 3,
        },
        "cluster_code": "E",
    },
    {
        "title": "Belly Breathing",
        "category": ContentCategory.BREATHING,
        "instructions": "Place one hand on your chest and one on your belly. Breathe in slowly through your nose for 4 seconds, feeling your belly rise more than your chest. Exhale slowly for 6 seconds. Repeat for 5 rounds.",
        "extra_data": {
            "pattern": {"inhale": 4, "hold": 0, "exhale": 6, "hold_after_exhale": 0},
            "rounds": 5,
        },
        "cluster_code": "E",
    },
    {
        "title": "Extended Exhale Breathing",
        "category": ContentCategory.BREATHING,
        "instructions": "Inhale through your nose for 4 seconds, then exhale slowly through your mouth for 8 seconds — twice as long as your inhale. Repeat for 5 rounds.",
        "extra_data": {
            "pattern": {"inhale": 4, "hold": 0, "exhale": 8, "hold_after_exhale": 0},
            "rounds": 5,
        },
        "cluster_code": "E",
    },
    {
        "title": "Coherent Breathing",
        "category": ContentCategory.BREATHING,
        "instructions": "Breathe in for 5 seconds and out for 5 seconds, keeping a steady, even rhythm. Continue for about 2 minutes.",
        "extra_data": {
            "pattern": {"inhale": 5, "hold": 0, "exhale": 5, "hold_after_exhale": 0},
            "rounds": 12,
        },
        "cluster_code": "E",
    },
    {
        "title": "A Moment of Ease",
        "category": ContentCategory.JOURNALING,
        "instructions": "Write about a moment today when you felt even slightly safe or at ease. What made that moment different?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "A Repeating Thought",
        "category": ContentCategory.JOURNALING,
        "instructions": "What is one thought that has been repeating in your mind lately? Write it down, then write one gentler way to look at it.",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "Who You Were Before",
        "category": ContentCategory.JOURNALING,
        "instructions": "Describe a time before your difficult experience when you felt strong or capable. What did that version of you know?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "What You'd Tell a Friend",
        "category": ContentCategory.JOURNALING,
        "instructions": "If a close friend were going through what you're going through, what would you want to say to them?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "Your Body Today",
        "category": ContentCategory.JOURNALING,
        "instructions": "Write about one small thing your body did well today — even just getting through it.",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "What You Wish People Understood",
        "category": ContentCategory.JOURNALING,
        "instructions": "What is something you wish people understood about what you've been carrying?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "A Moment of Kindness",
        "category": ContentCategory.GRATITUDE,
        "instructions": "Name one person who has shown you kindness recently, even in a small way.",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "A Small Comfort",
        "category": ContentCategory.GRATITUDE,
        "instructions": "What is one part of your daily routine that brings you a small sense of comfort?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "A Calmer Place",
        "category": ContentCategory.GRATITUDE,
        "instructions": "Think of a place where you feel even slightly calmer. What is it about that place?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "What Your Body Allowed",
        "category": ContentCategory.GRATITUDE,
        "instructions": "What is one thing your body allowed you to do today — walk, breathe, rest?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "Something to Look Forward To",
        "category": ContentCategory.GRATITUDE,
        "instructions": "Name one thing you are looking forward to, however small.",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "A Strength You Carry",
        "category": ContentCategory.GRATITUDE,
        "instructions": "What is something about yourself that has helped you get through hard days?",
        "extra_data": None,
        "cluster_code": "D",
    },
    {
        "title": "Riddle: Keys and Space",
        "category": ContentCategory.RIDDLE,
        "instructions": "I have keys but no locks, space but no room, you can enter but not go inside. What am I?",
        "extra_data": {"answer": "A keyboard"},
        "cluster_code": "E",
    },
    {
        "title": "Riddle: Footsteps",
        "category": ContentCategory.RIDDLE,
        "instructions": "The more you take, the more you leave behind. What am I?",
        "extra_data": {"answer": "Footsteps"},
        "cluster_code": "E",
    },
    {
        "title": "Riddle: The Egg",
        "category": ContentCategory.RIDDLE,
        "instructions": "What has to be broken before you can use it?",
        "extra_data": {"answer": "An egg"},
        "cluster_code": "E",
    },
    {
        "title": "Riddle: The Echo",
        "category": ContentCategory.RIDDLE,
        "instructions": "I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?",
        "extra_data": {"answer": "An echo"},
        "cluster_code": "E",
    },
    {
        "title": "Riddle: The Calendar",
        "category": ContentCategory.RIDDLE,
        "instructions": "What month of the year has 28 days?",
        "extra_data": {"answer": "All of them"},
        "cluster_code": "E",
    },
    {
        "title": "Riddle: The Letter M",
        "category": ContentCategory.RIDDLE,
        "instructions": "What comes once in a minute, twice in a moment, but never in a thousand years?",
        "extra_data": {"answer": "The letter M"},
        "cluster_code": "E",
    },
]


def seed_recovery_content():
    db = SessionLocal()

    try:
        clusters = db.query(PTSDCluster).all()
        cluster_by_code = {cluster.code: cluster for cluster in clusters}

        if len(cluster_by_code) < 4:
            print("PTSD clusters not found. Run seed_ptsd_clusters.py first.")
            return

        for activity_data in ACTIVITIES:
            existing = (
                db.query(RecoveryContent)
                .filter(RecoveryContent.title == activity_data["title"])
                .first()
            )

            if existing:
                print(f"'{activity_data['title']}' already exists, skipping.")
                continue

            content = RecoveryContent(
                title=activity_data["title"],
                category=activity_data["category"],
                instructions=activity_data["instructions"],
                extra_data=activity_data["extra_data"],
            )

            db.add(content)
            db.commit()
            db.refresh(content)

            cluster = cluster_by_code[activity_data["cluster_code"]]

            link = ContentClusterTarget(
                content_id=content.id,
                cluster_id=cluster.id,
            )

            db.add(link)
            db.commit()

            print(
                f"Created '{activity_data['title']}' ({activity_data['category'].value})"
            )

        print("Recovery content seeding complete.")

    finally:
        db.close()


if __name__ == "__main__":
    seed_recovery_content()