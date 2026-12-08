import json
import re
from rapidfuzz import process, fuzz

# Load the real symptom labels your model knows
SYMPTOM_LIST_PATH = "symptom_list.json"
SYMPTOMS = json.load(open(SYMPTOM_LIST_PATH, encoding="utf-8"))

# Precompute a lowercase copy for matching
SYMPTOMS_LC = [s.lower() for s in SYMPTOMS]

# Common location/timing tokens to strip when building base phrases (safety)
LOCATION_TOKENS = set("""
forehead face facial cheek jawline nose mouth lip eyelid ear scalp hairline neck chest back shoulder arm elbow
hand palm finger nail cuticle abdomen belly stomach groin thigh hip knee shin calf leg ankle foot heel sole toe
armpit axilla genital buttock perineum
left right both bilateral unilateral upper lower inner outer dorsal ventral
""".split())

TIME_TOKENS = set("""
days day weeks week months month years year chronic acute sudden recurrent persistent intermittent
""".split())

def clean_base_phrase(s: str) -> str:
    s = s.lower()
    s = re.sub(r"[^a-z0-9\s\-']", " ", s)
    words = [w for w in s.split() if w not in LOCATION_TOKENS and w not in TIME_TOKENS]
    s2 = " ".join(words)
    s2 = re.sub(r"\s+", " ", s2).strip()
    return s2

def expand_bases_to_known_labels(base_phrases, max_matches_per_base=4, score_cutoff=82):
    """
    For each base phrase (e.g., 'dry flaky patch'),
    find up to N closest dataset labels (from symptom_list.json).
    """
    matched = []
    for base in base_phrases:
        q = clean_base_phrase(base)
        if not q:
            continue
        # RapidFuzz: best partial ratio + token sorting robustness
        candidates = process.extract(
            q, SYMPTOMS_LC, scorer=fuzz.token_set_ratio, limit=max_matches_per_base, score_cutoff=score_cutoff
        )
        for cand_text, score, idx in candidates:
            matched.append(SYMPTOMS[idx])  # return original-casing dataset label
    # De-duplicate while preserving order
    seen = set()
    deduped = []
    for m in matched:
        key = m.lower()
        if key not in seen:
            seen.add(key)
            deduped.append(m)
    return deduped

def inject_known_labels_into_text(text, known_labels, weight=2):
    """
    Append the exact labels (multiple times if desired) to bias TF-IDF.
    """
    t = text
    for lab in known_labels:
        # repeat each label 'weight' times to ensure TF-IDF picks it up
        t += (" " + lab.lower()) * max(1, weight)
    return t
