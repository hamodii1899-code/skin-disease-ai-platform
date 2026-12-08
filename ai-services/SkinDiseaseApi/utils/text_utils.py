import json
import joblib
import torch
import numpy as np
from transformers import AutoTokenizer, AutoModelForSequenceClassification

# ============================
# DEVICE
# ============================
DEVICE = torch.device("cuda" if torch.cuda.is_available() else "cpu")

# ============================
# TEXT MODEL PATHS
# ============================
BASE = "symptommodels"

rf = joblib.load(f"{BASE}/rf.pkl")
mlb = joblib.load(f"{BASE}/mlb_b.pkl")

with open(f"{BASE}/symptom_booster.json", "r") as f:
    symptom_synonyms = json.load(f)

with open(f"{BASE}/all_symptoms.json", "r") as f:
    all_symptoms = json.load(f)

tokenizer = AutoTokenizer.from_pretrained(f"{BASE}/berttweet_improved")
text_model = AutoModelForSequenceClassification.from_pretrained(f"{BASE}/berttweet_improved")
text_model.to(DEVICE).eval()

SYMPTOM_THRESHOLD = 0.55

# ============================
# HELPER FUNCTIONS
# ============================
def booster_symptoms(text):
    text = text.lower()
    detected = []
    for sym, synonyms in symptom_synonyms.items():
        for phrase in synonyms:
            if phrase.lower() in text:
                detected.append(sym)
                break
    return detected

def bert_symptoms(text, threshold=SYMPTOM_THRESHOLD, top_k=3):
    enc = tokenizer(text, padding=True, truncation=True, max_length=128, return_tensors="pt").to(DEVICE)
    with torch.no_grad():
        logits = text_model(**enc).logits[0].cpu().numpy()
    proba = 1 / (1 + np.exp(-logits))
    idx = np.where(proba >= threshold)[0]
    if len(idx) == 0:
        idx = np.argsort(proba)[-top_k:]
    return [all_symptoms[i] for i in idx]

def extract_symptoms(text):
    boost = booster_symptoms(text)
    bert = bert_symptoms(text)
    final = sorted(set(boost + bert))
    return final

def predict_text_disease(symptoms):
    """
    Returns top-1 disease and top-3 diseases list
    """
    X = mlb.transform([symptoms])
    proba = rf.predict_proba(X)[0]
    top_idx = np.argsort(proba)[::-1][:3]
    result = [{"disease": rf.classes_[i], "confidence": float(proba[i])} for i in top_idx]
    return result[0]["disease"], result
