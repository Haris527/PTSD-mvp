from app.data.pcl5_questions import PCL5_QUESTIONS


PROBABLE_PTSD_CUTOFF = 31

CLUSTER_ITEM_NUMBERS = {
    "B": [1, 2, 3, 4, 5],
    "C": [6, 7],
    "D": [8, 9, 10, 11, 12, 13, 14],
    "E": [15, 16, 17, 18, 19, 20],
}


def validate_answers(answers: dict) -> None:
    expected_items = {
        str(question["item_number"]) for question in PCL5_QUESTIONS
    }

    provided_items = set(answers.keys())

    if expected_items != provided_items:
        raise ValueError(
            "Answers must include a score for all 20 questions, and no extra items."
        )

    for item_number, score in answers.items():
        if not isinstance(score, int) or score < 0 or score > 4:
            raise ValueError(
                f"Score for item {item_number} must be an integer between 0 and 4."
            )


def calculate_total_score(answers: dict) -> int:
    return sum(answers.values())


def calculate_cluster_scores(answers: dict) -> dict:
    cluster_totals = {}

    for cluster_code, item_numbers in CLUSTER_ITEM_NUMBERS.items():
        cluster_totals[cluster_code] = sum(
            answers[str(item_number)] for item_number in item_numbers
        )

    return cluster_totals


def is_probable_ptsd(total_score: int) -> bool:
    return total_score >= PROBABLE_PTSD_CUTOFF