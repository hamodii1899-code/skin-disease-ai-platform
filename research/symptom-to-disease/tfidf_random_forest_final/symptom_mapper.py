import json

def load_booster(filepath="symptom_booster.json"):
    with open(filepath, "r") as f:
        return json.load(f)

def boost_text(text, booster):
    text = text.lower()
    boosted = []
    for keyword, expansions in booster.items():
        if keyword in text:
            boosted.extend(expansions)
        for synonym in expansions:
            if synonym in text:
                boosted.append(keyword)
    return " ".join(boosted)
