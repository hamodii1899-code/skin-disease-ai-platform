from flask import Flask, request, jsonify
import joblib
import re
import string

# Create Flask app
app = Flask(__name__)

# Load model and vectorizer on startup
print("Loading model and vectorizer...")
model = joblib.load("logistic_regression_toxic.pkl")
vectorizer = joblib.load("tfidf_vectorizer.pkl")

target_cols = ["toxic", "severe_toxic", "obscene", "threat", "insult", "identity_hate"]

def clean_text(text):
    """Clean text the same way as during training"""
    text = text.lower()
    text = re.sub(f"[{re.escape(string.punctuation)}]", "", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text

@app.route("/predict", methods=["POST"])
def predict():
    try:
        # Get JSON input
        data = request.get_json()
        comment = data.get("comment", "")
        
        if not comment:
            return jsonify({"error": "Please provide a 'comment' field in the request body"}), 400

        # Clean and transform
        cleaned = clean_text(comment)
        tfidf = vectorizer.transform([cleaned])
        
        # Predict probabilities
        probabilities = model.predict_proba(tfidf)
        
        # Format results
        probs = {}
        labels = {}
        for i, col in enumerate(target_cols):
            prob = float(probabilities[i][0][1])  # P(label=1)
            probs[col] = round(prob, 4)
            labels[col] = 1 if prob >= 0.5 else 0

        return jsonify({
            "comment": comment,
            "probabilities": probs,
            "labels": labels
        })

    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "status": "API is running",
        "model": "Logistic Regression for Toxic Comment Classification",
        "endpoint": "/predict (POST)",
        "example_usage": "Send POST to http://localhost:5000/predict with JSON: {\"comment\": \"Your text here\"}"
    })

if __name__ == "__main__":
    print("\n✅ Server starting...")
    print("🚀 Full URL for predictions: http://localhost:5000/predict")
    print("📝 Send a POST request with JSON body: {\"comment\": \"Your comment here\"}")
    print("ℹ️  Example: curl -X POST http://localhost:5000/predict -H \"Content-Type: application/json\" -d '{\"comment\":\"You are awesome!\"}'")
    app.run(host="0.0.0.0", port=8003, debug=False)
    