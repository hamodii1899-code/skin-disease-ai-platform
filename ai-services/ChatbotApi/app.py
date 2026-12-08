from flask import Flask, request, jsonify
from flask_cors import CORS
import json
import re
import string

import faiss
from sentence_transformers import SentenceTransformer
import numpy as np

import torch
from transformers import T5Tokenizer, T5ForConditionalGeneration

# ---------------------------------------------------------
# 1) Load Q&A dataset
# ---------------------------------------------------------
DATA_PATH = "QASkinDiseaseDataset (1).json"

with open(DATA_PATH, "r", encoding="utf-8") as f:
    data = json.load(f)

# ---------------------------------------------------------
# 2) Preprocessing helpers
# ---------------------------------------------------------

def clean_text(text: str) -> str:
    text = text.lower()
    text = re.sub(r"[{}]".format(string.punctuation), "", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text

for item in data:
    item["question_clean"] = clean_text(item["question"])
    item["answer_clean"] = clean_text(item["answer"])

ALL_DISEASES = sorted({item.get("disease_name", "") for item in data if item.get("disease_name")})

# ---------------------------------------------------------
# 3) Load Expert System KB from JSON
# ---------------------------------------------------------
with open("treatment_kb.json", "r", encoding="utf-8") as f:
    expert_treatments = json.load(f)

# ---------------------------------------------------------
# 4) Embedding model for derm question detection
# ---------------------------------------------------------
embedder = SentenceTransformer("all-MiniLM-L6-v2")
disease_questions = [item["question"] for item in data]
embeddings = embedder.encode(disease_questions, convert_to_numpy=True)
index = faiss.IndexFlatL2(embeddings.shape[1])
index.add(embeddings)

def is_derma_question(q: str, threshold: float = 0.45) -> bool:
    q_emb = embedder.encode([q])
    D, I = index.search(q_emb, 1)
    similarity = 1 / (1 + D[0][0])
    return similarity >= threshold

# ---------------------------------------------------------
# 5) Treatment intent + disease inference
# ---------------------------------------------------------

def is_treatment_question(question: str) -> bool:
    q = question.lower()
    keywords = [
        "treatment","treat","cure","heal","remedy","manage",
        "get rid of","fix","solution","therapy","medication",
        "medicine","procedure"
    ]
    return any(k in q for k in keywords)

def infer_disease_from_question(question: str):
    q = question.lower()
    best_disease = None
    best_score = 0
    for disease in ALL_DISEASES:
        words = disease.replace("_", " ").lower().split()
        score = sum(1 for w in words if w in q)
        if score > best_score:
            best_score = score
            best_disease = disease
    return best_disease if best_score > 0 else None

# ---------------------------------------------------------
# 6) Load T5 Model (fine-tuned)
# ---------------------------------------------------------
MODEL_NAME_OR_PATH = "derma_flan_t5"
tokenizer = T5Tokenizer.from_pretrained(MODEL_NAME_OR_PATH)
model = T5ForConditionalGeneration.from_pretrained(MODEL_NAME_OR_PATH)
device = "cuda" if torch.cuda.is_available() else "cpu"
model.to(device)

def generate_model_answer(question: str) -> str:
    is_ar = any("\u0600" <= c <= "\u06FF" for c in question)
    prompt = f"السؤال: {question}\nالجواب:" if is_ar else f"Question: {question}\nAnswer:"
    inputs = tokenizer(prompt, return_tensors="pt").to(device)
    out = model.generate(**inputs, max_length=128)
    return tokenizer.decode(out[0], skip_special_tokens=True).strip()

# ---------------------------------------------------------
# 7) Expert System Interactive Memory
# ---------------------------------------------------------
user_sessions = {}   # { user_id: { "awaiting_treatment_choice": bool, "disease": str } }

def get_selected_treatment(disease, choice):
    category = {"1": "topical", "2": "natural", "3": "procedure"}.get(choice)
    if not category:
        return None
    treatments = expert_treatments.get(disease, {}).get(category, [])
    if not treatments:
        return None
    pretty = disease.replace("_", " ").title()
    answer = f"Selected treatment for {pretty} – ({category.title()}):\n"
    for t in treatments:
        answer += f"- {t}\n"
    return answer

# ---------------------------------------------------------
# 8) Flask API Logic
# ---------------------------------------------------------
app = Flask(__name__)
CORS(app)

@app.route("/chat", methods=["POST"])
def chat():
    data = request.get_json(force=True, silent=True) or {}
    user_id = data.get("user_id")
    question = data.get("message") or data.get("question")

    if not user_id or not question:
        return jsonify({"error": "JSON must contain 'user_id' and 'message'"}), 400

    # --- If user is choosing treatment type
    session = user_sessions.get(user_id)
    if session and session.get("awaiting_treatment_choice"):
        answer = get_selected_treatment(session["disease"], question.strip())
        if answer:
            user_sessions.pop(user_id, None)
            return jsonify({
                "answer": answer,
                "handled_by": "expert_system",
                "awaiting_treatment_choice": False,
                "disease": session["disease"]
            })
        return jsonify({
            "answer": "Please choose 1, 2, or 3.",
            "handled_by": "expert_system",
            "awaiting_treatment_choice": True,
            "disease": session["disease"]
        })

    # --- First message from user
    if not is_derma_question(question):
        return jsonify({
            "answer": "❌ Sorry, I am a dermatology assistant only. I cannot answer general questions.",
            "handled_by": "guard",
            "is_derma": False
        })

    disease = infer_disease_from_question(question)

    if is_treatment_question(question) and disease in expert_treatments:
        user_sessions[user_id] = {"awaiting_treatment_choice": True, "disease": disease}
        return jsonify({
            "answer": "How do you want the treatment?\n1. Topical\n2. Natural\n3. Procedure",
            "handled_by": "expert_system",
            "awaiting_treatment_choice": True,
            "disease": disease
        })

    # fallback to LLM
    model_answer = generate_model_answer(question)
    return jsonify({
        "answer": model_answer,
        "handled_by": "llm",
        "is_derma": True,
        "disease": disease,
        "is_treatment_question": is_treatment_question(question)
    })

@app.route("/")
def health():
    return jsonify({"status": "ok", "message": "Dermatology chatbot API is running."})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000, debug=False)
