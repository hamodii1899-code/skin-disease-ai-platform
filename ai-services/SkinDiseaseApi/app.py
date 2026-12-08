from flask import Flask, request, jsonify
from flask_cors import CORS

# Import helpers
from utils.image_utils import predict_image
from utils.text_utils import extract_symptoms, predict_text_disease

# ============================
# FLASK APP
# ============================
app = Flask(__name__)
CORS(app)

# ============================
# UNIFIED PREDICTION LOGIC
# ============================
def unify_prediction(image_bytes, description):
    # --- Run models ---
    img_result = predict_image(image_bytes)
    text_symptoms = extract_symptoms(description)
    text_top1, text_top3 = predict_text_disease(text_symptoms)

    img_disease = img_result["disease"]
    img_conf = img_result["confidence"]
    text_disease = text_top1
    text_top3_list = [d["disease"] for d in text_top3]

    # --- CASE 1: SAME ---
    if img_disease == text_disease:
        return {
            "final_disease": img_disease,
            "confidence": round((img_conf + text_top3[0]["confidence"])/2,3),
            "source": "image + text",
            "certainty": "high"
        }

    # --- CASE 2: RE-RUN ONCE ---
    img_result2 = predict_image(image_bytes)
    text_symptoms2 = extract_symptoms(description)
    text_top1_2, text_top3_2 = predict_text_disease(text_symptoms2)

    if img_result2["disease"] == text_top1_2:
        return {
            "final_disease": img_result2["disease"],
            "confidence": round((img_result2["confidence"] + text_top3_2[0]["confidence"])/2,3),
            "source": "image + text (rechecked)",
            "certainty": "medium"
        }

    # --- CASE 3: IMAGE IN TOP-3 TEXT ---
    if img_disease in text_top3_list:
        return {
            "final_disease": img_disease,
            "confidence": img_conf,
            "source": "image matched text top-3",
            "certainty": "medium"
        }

    # --- CASE 4: FALLBACK ---
    return {
        "final_disease": img_disease,
        "confidence": img_conf,
        "source": "image only",
        "certainty": "low",
        "note": f"I am not 100% sure, but I guess it is {img_disease}"
    }

# ============================
# FLASK ROUTE
# ============================
@app.route("/predict", methods=["POST"])
def api_predict():
    if "image" not in request.files or "text" not in request.form:
        return jsonify({"error": "Missing 'image' or 'text'"}), 400

    image_bytes = request.files["image"].read()
    description = request.form["text"]

    result = unify_prediction(image_bytes, description)
    return jsonify(result)

# ============================
# RUN APP
# ============================
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8001)
