from app.core.database import SessionLocal
from app.models.ptsd_cluster import PTSDCluster


CLUSTERS = [
    {
        "code": "B",
        "name": "Intrusion",
        "description": "Repeated, unwanted memories, dreams, or flashbacks of the stressful experience.",
    },
    {
        "code": "C",
        "name": "Avoidance",
        "description": "Avoiding thoughts, feelings, or reminders connected to the stressful experience.",
    },
    {
        "code": "D",
        "name": "Negative Alterations in Cognition and Mood",
        "description": "Negative beliefs, blame, loss of interest, or feeling cut off from others since the experience.",
    },
    {
        "code": "E",
        "name": "Alterations in Arousal and Reactivity",
        "description": "Feeling on edge, irritable, easily startled, or having trouble concentrating or sleeping.",
    },
]


def seed_clusters():
    db = SessionLocal()

    try:
        for cluster_data in CLUSTERS:
            existing = (
                db.query(PTSDCluster)
                .filter(PTSDCluster.code == cluster_data["code"])
                .first()
            )

            if existing:
                print(f"Cluster {cluster_data['code']} already exists, skipping.")
                continue

            cluster = PTSDCluster(**cluster_data)
            db.add(cluster)
            print(f"Created cluster {cluster_data['code']} - {cluster_data['name']}")

        db.commit()
        print("Cluster seeding complete.")

    finally:
        db.close()


if __name__ == "__main__":
    seed_clusters()