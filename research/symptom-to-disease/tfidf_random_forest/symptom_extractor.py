import re
import json
from sklearn.preprocessing import MultiLabelBinarizer
from synonym_mapper import expand_text

# Load booster and known symptoms
with open("symptom_booster.json") as f:
    booster = json.load(f)
with open("symptom_list.json") as f:
    known_symptoms = json.load(f)

def extract_symptoms(user_text, vectorizer, symptom_model, symptom_list):
    # Expand text with booster
    expanded = expand_text(user_text, booster)
    print("\nBOOSTED TEXT:\n", expanded)

    # Vectorize and predict
    X = vectorizer.transform([expanded])
    predictions = symptom_model.predict(X)

    detected = []
    for idx, present in enumerate(predictions[0]):
        if present == 1:
            detected.append(symptom_list[idx])
    return detected
