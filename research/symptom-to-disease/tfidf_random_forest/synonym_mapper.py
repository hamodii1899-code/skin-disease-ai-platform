import re

def expand_text(text, booster_dict):
    text = text.lower()
    expansion = []
    for base, synonyms in booster_dict.items():
        for synonym in synonyms:
            if synonym.lower() in text:
                expansion.append(base)
    return text + " " + " ".join(expansion)
