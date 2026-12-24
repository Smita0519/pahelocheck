import pytest

from rules import decide

# score, age_hours, premature, danger_signs, expected colour
CASES = [
    (0.10, 72, False, ["not_feeding"], "RED"),
    (0.90, 72, False, [], "RED"),
    (0.60, 12, False, [], "RED"),
    (0.60, 24, False, [], "YELLOW"),
    (0.60, 72, True, [], "RED"),
    (0.60, 72, False, [], "YELLOW"),
    (0.10, 72, True, [], "YELLOW"),
    (0.10, 72, False, [], "GREEN"),
    (0.50, 72, False, [], "YELLOW"),
    (0.80, 72, False, [], "RED"),
    (None, 72, False, ["fits"], "RED"),
]


@pytest.mark.parametrize("score,age,early,signs,expected", CASES)
def test_rule(score, age, early, signs, expected):
    assert decide(score, 0.5, 0.8, age, early, signs)[0] == expected
