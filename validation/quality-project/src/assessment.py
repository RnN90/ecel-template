"""Helper determinístico de assessment com evidências sintéticas."""


def completed_ratio(passed: int, total: int) -> float:
    if total <= 0 or passed < 0 or passed > total:
        raise ValueError("Invalid assessment counts")
    return passed / total
