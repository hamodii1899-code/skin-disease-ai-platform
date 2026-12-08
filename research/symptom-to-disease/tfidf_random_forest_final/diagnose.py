import pickle, json
from symptom_mapper import boost_text, load_booster
from sklearn.feature_extraction.text import TfidfVectorizer
import numpy as np

# === 1. Load Models and Files ===
with open("finalone/tfidf_vectorizer.pkl", "rb") as f:
    vectorizer = pickle.load(f)

with open("finalone/symptom_model.pkl", "rb") as f:
    symptom_model = pickle.load(f)

with open("finalone/symptom_to_idx.json", "r") as f:
    symptom_list = json.load(f)

with open("finalone/disease_tree_model.pkl", "rb") as f:
    tree_model = pickle.load(f)

with open("finalone/label_encoder.pkl", "rb") as f:
    label_encoder = pickle.load(f)

# Load symptom booster
booster = load_booster("finalone/symptom_booster.json")

print("🩺 Symptom & Disease Models Loaded.\n")

# === 2. Run Diagnosis Loop ===
while True:
    text = input("Enter patient description:\n> ").strip().lower()
    if text in ["exit", "quit"]:
        print("👋 Exiting diagnosis.")
        break

    # === 3. Boosting the input ===
    boosted_text = text + " " + boost_text(text, booster)
    print("\nBOOSTED TEXT FOR MODEL:\n", boosted_text)

    # === 4. Predict Symptoms ===
    X_input = vectorizer.transform([boosted_text])
    y_pred = symptom_model.predict(X_input)[0]
    detected_symptoms = [symptom_list[i] for i, val in enumerate(y_pred) if val == 1]

    print("\n--- Diagnosis Result ---")
    print("Patient text:\n", text)
    print("\nDetected symptoms:\n", detected_symptoms)

    # === 5. Predict Disease if any symptoms were found ===
    if detected_symptoms:
        # Create symptom vector
        symptom_vector = np.zeros(len(symptom_list))
        for symptom in detected_symptoms:
            if symptom in symptom_list:
                idx = symptom_list.index(symptom)
                symptom_vector[idx] = 1
        symptom_vector = symptom_vector.reshape(1, -1)

        # Predict disease
        disease_idx = tree_model.predict(symptom_vector)[0]
        disease = label_encoder.inverse_transform([disease_idx])[0]

        print("\nPredicted disease:\n", disease)
    else:
        print("\nPredicted disease:\n Unknown (no symptoms detected)")

    print("="*50)
