from flask import Flask, request, jsonify
from flask_cors import CORS
import torch
import numpy as np
import joblib
import json
from transformers import AutoTokenizer, AutoModelForSequenceClassification

# ============================================================
# Load All Models + Files
# ============================================================

BASE = "symptommodels"

# Load synonym booster (symptom → synonym list)
with open(f"{BASE}/symptom_booster.json", "r") as f:
    symptom_synonyms = json.load(f)

# Proper symptom list
with open(f"{BASE}/all_symptoms.json", "r") as f:
    all_symptoms = json.load(f)

# Load BERTweet model
tokenizer = AutoTokenizer.from_pretrained(f"{BASE}/berttweet_model")
model = AutoModelForSequenceClassification.from_pretrained(f"{BASE}/berttweet_model")
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
model.to(device).eval()

# Load RandomForest + encoder
rf = joblib.load(f"{BASE}/rf.pkl")
mlb = joblib.load(f"{BASE}/mlb_b.pkl")


# ============================================================
# Booster (same logic as COLAB)
# ============================================================
def booster_symptoms(text):
    text = text.lower()
    detected = []

    for sym, synonyms in symptom_synonyms.items():
        for phrase in synonyms:
            if phrase.lower() in text:
                detected.append(sym)
                break

    return detected


# ============================================================
# BERTweet Symptom Extraction
# ============================================================

SYMPTOM_THRESHOLD = 0.55

def bert_symptoms(text, threshold=SYMPTOM_THRESHOLD, top_k=3):
    enc = tokenizer(
        text,
        padding=True,
        truncation=True,
        max_length=128,
        return_tensors="pt"
    ).to(device)

    with torch.no_grad():
        logits = model(**enc).logits[0].cpu().numpy()

    proba = 1 / (1 + np.exp(-logits))
    idx = np.where(proba >= threshold)[0]

    if len(idx) == 0:
        idx = np.argsort(proba)[-top_k:]

    return [all_symptoms[i] for i in idx]


def extract_symptoms(text):
    boost = booster_symptoms(text)
    bert  = bert_symptoms(text)
    final = sorted(set(boost + bert))
    return final


# ============================================================
# Disease Prediction
# ============================================================

def predict_disease(symptoms):
    X = mlb.transform([symptoms])
    proba = rf.predict_proba(X)[0]

    top_idx = np.argsort(proba)[::-1][:3]

    result = [
        {"disease": rf.classes_[i], "confidence": float(proba[i])}
        for i in top_idx
    ]

    return result[0]["disease"], result


# ============================================================
# FLASK API
# ============================================================

app = Flask(__name__)
CORS(app)

@app.route("/predict", methods=["POST"])
def api_predict():
    data = request.get_json()

    if not data or "text" not in data:
        return jsonify({"error": "Missing 'text' field"}), 400

    text = data["text"]

    symptoms = extract_symptoms(text)
    main_disease, top3 = predict_disease(symptoms)

    return jsonify({
        "extracted_symptoms": symptoms,
        "predicted_disease": main_disease,
        "top_3_diseases": top3
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
