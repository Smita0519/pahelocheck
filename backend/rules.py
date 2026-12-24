def decide(score, low, high, age_hours, premature, danger_signs):
    if danger_signs:
        return "RED", ["danger_sign"]
    if score >= high:
        return "RED", ["high_score"]
    jaundice = score >= low
    if jaundice and age_hours < 24:
        return "RED", ["jaundice_score", "under_24_hours"]
    if jaundice and premature:
        return "RED", ["jaundice_score", "premature"]
    if jaundice:
        return "YELLOW", ["jaundice_score"]
    if premature:
        return "YELLOW", ["premature"]
    return "GREEN", []
