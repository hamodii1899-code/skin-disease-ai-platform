import joblib
import json
import os
from symptom_extractor import extract_symptoms
from sklearn.tree import DecisionTreeClassifier
from sklearn.preprocessing import LabelEncoder

# Load models and files
SYMPTOM_MODEL_PATH = "final_models/symptom_model.pkl"
VECTORIZER_PATH = "final_models/tfidf_vectorizer.pkl"
TREE_MODEL_PATH = "final_models/disease_tree_model.pkl"
ENCODER_PATH = "final_models/label_encoder.pkl"
SYMPTOM_TO_IDX_PATH = "symptom_to_idx.json"

# Load models
symptom_model = joblib.load(SYMPTOM_MODEL_PATH)
vectorizer = joblib.load(VECTORIZER_PATH)
tree_model = joblib.load(TREE_MODEL_PATH)
label_encoder = joblib.load(ENCODER_PATH)

# Load symptom index map
with open(SYMPTOM_TO_IDX_PATH, "r") as f:
    symptom_to_idx = json.load(f)
symptom_list = list(symptom_to_idx.keys())

# Input
user_input = input("Enter patient description:\n> ")

# Extract symptoms
detected_symptoms = extract_symptoms(user_input, vectorizer, symptom_model, symptom_list)

# Predict disease
if detected_symptoms:
    binary_vector = [1 if sym in detected_symptoms else 0 for sym in symptom_list]
    prediction = tree_model.predict([binary_vector])[0]
    disease = label_encoder.inverse_transform([prediction])[0]
else:
    disease = "Unknown (no symptoms detected)"

# Display result
print("\n--- Diagnosis Result ---")
print("Patient text:\n", user_input)
print("\nDetected symptoms:\n", detected_symptoms)
print("\nPredicted disease:\n", disease)
