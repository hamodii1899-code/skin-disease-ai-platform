from flask import Flask, request, jsonify
import torch
import torch.nn as nn
from torchvision import models, transforms
from PIL import Image
import io

# =====================================================
# CONFIG
# =====================================================
DEVICE = "cuda" if torch.cuda.is_available() else "cpu"
MODEL_PATH = "Best.pt"

# ⚠️ MUST match ImageFolder order during training
# print(full_train.classes)  → ['blood', 'not_blood']
CLASS_NAMES = ["blood", "not_blood"]

# Blood decision threshold
BLOOD_THRESHOLD = 0.9999   # عدله حسب نتائج الـ validation

# =====================================================
# MODEL
# =====================================================
model = models.efficientnet_b0(weights=None)
model.classifier[1] = nn.Linear(
    model.classifier[1].in_features,
    2
)

state = torch.load(MODEL_PATH, map_location=DEVICE)
model.load_state_dict(state)

model.to(DEVICE)
model.eval()

# =====================================================
# TRANSFORMS (must match validation)
# =====================================================
val_tf = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize(
        mean=[0.485, 0.456, 0.406],
        std=[0.229, 0.224, 0.225]
    )
])

# =====================================================
# FLASK APP
# =====================================================
app = Flask(__name__)

@app.route("/predict", methods=["POST"])
def predict():
    if "image" not in request.files:
        return jsonify({"error": "No image provided"}), 400

    try:
        img = Image.open(
            io.BytesIO(request.files["image"].read())
        ).convert("RGB")
    except Exception:
        return jsonify({"error": "Invalid image file"}), 400

    x = val_tf(img).unsqueeze(0).to(DEVICE)

    with torch.no_grad():
        logits = model(x)
        probs = torch.softmax(logits, dim=1)

        blood_prob = probs[0, 0].item()      # class "blood"
        not_blood_prob = probs[0, 1].item()  # class "not_blood"

    # ===== DECISION LOGIC =====
    if blood_prob >= BLOOD_THRESHOLD:
        result = "blood"
        confidence = blood_prob
    else:
        result = "not_blood"
        confidence = not_blood_prob

    return jsonify({
        "result": result,
        "confidence": round(confidence, 4),
        "blood_probability": round(blood_prob, 4)
    })


@app.route("/")
def health():
    return jsonify({
        "status": "ok",
        "service": "Blood Detection API"
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8004, debug=False)
