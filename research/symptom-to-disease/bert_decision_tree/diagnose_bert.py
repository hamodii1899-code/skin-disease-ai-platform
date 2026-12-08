import json
import numpy as np
import joblib
import torch
from transformers import DistilBertTokenizerFast, DistilBertForSequenceClassification

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

MODEL_DIR = "models_bert/"  # copy folder from Drive to your project

# ---- Load BERT symptom model ----
bert_model_path = MODEL_DIR + "bert_symptom_model"
tokenizer = DistilBertTokenizerFast.from_pretrained(bert_model_path)
bert_model = DistilBertForSequenceClassification.from_pretrained(bert_model_path)
bert_model.to(device)
bert_model.eval()

# ---- Load symptom info ----
with open(MODEL_DIR + "symptom_list.json", "r", encoding="utf-8") as f:
    symptom_list = json.load(f)

with open(MODEL_DIR + "symptom_to_idx.json", "r", encoding="utf-8") as f:
    symptom_to_idx = json.load(f)

# ---- Load decision tree + label encoder ----
tree_clf      = joblib.load(MODEL_DIR + "disease_tree_model.pkl")
label_encoder = joblib.load(MODEL_DIR + "label_encoder.pkl")


def predict_symptoms_from_text(text, threshold=0.5):
    enc = tokenizer(
        text,
        truncation=True,
        padding='max_length',
        max_length=256,
        return_tensors='pt'
    )
    input_ids      = enc["input_ids"].to(device)
    attention_mask = enc["attention_mask"].to(device)

    with torch.no_grad():
        outputs = bert_model(
            input_ids=input_ids,
            attention_mask=attention_mask
        )
        logits = outputs.logits  # (1, num_labels)
        probs = torch.sigmoid(logits).cpu().numpy()[0]

    predicted_symptoms = [
        symptom_list[i]
        for i, p in enumerate(probs)
        if p >= threshold
    ]
    return predicted_symptoms



def predict_disease_from_symptoms(symptoms):
    vec = np.zeros(len(symptom_list), dtype=int)
    for s in symptoms:
        s_norm = s.strip().lower()
        if s_norm in symptom_to_idx:
            idx = symptom_to_idx[s_norm]
            vec[idx] = 1
    disease_id = tree_clf.predict([vec])[0]
    disease_name = label_encoder.inverse_transform([disease_id])[0]
    return disease_name



def diagnose_from_text(text, threshold=0.5):
    symptoms = predict_symptoms_from_text(text, threshold=threshold)
    
    if not symptoms:
        return {
            "text": text,
            "symptoms": [],
            "disease": "Unknown (no symptoms detected)"
        }
    
    disease = predict_disease_from_symptoms(symptoms)
    return {
        "text": text,
        "symptoms": symptoms,
        "disease": disease
    }

if __name__ == "__main__":
    user_text = input("Enter patient description:\n> ")
    result = diagnose_from_text(user_text, threshold=0.5)
    print("\n--- Diagnosis Result ---")
    print("Patient text:")
    print(result["text"])
    print("\nDetected symptoms:")
    print(result["symptoms"])
    print("\nPredicted disease:")
    print(result["disease"])
