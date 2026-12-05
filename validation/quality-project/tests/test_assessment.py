import pytest

from assessment import completed_ratio


def test_completed_ratio() -> None:
    assert completed_ratio(3, 4) == 0.75


def test_invalid_counts() -> None:
    with pytest.raises(ValueError):
        completed_ratio(2, 1)
