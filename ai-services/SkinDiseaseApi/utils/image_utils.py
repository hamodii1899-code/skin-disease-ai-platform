import torch
from torchvision import models, transforms
from PIL import Image
import io
import os

# ============================
# DEVICE
# ============================
DEVICE = torch.device("cuda" if torch.cuda.is_available() else "cpu")

# ============================
# IMAGE MODEL CONFIG
# ============================
# ============================
NUM_CLASSES = 26  # total number of skin diseases
CLASS_NAMES = [
    "acne_rosacea",
    "actinic_keratosis_basal_carcinoma",
    "atopic_dermatitis",
    "bacterial_infections",
    "bullous_disease",
    "contact_dermatitis",
    "dermatofibroma",
    "drug_eruptions",
    "eczema",
    "fungal_infections",
    "hair_disorders",
    "herpes_hp_stds",
    "infestations_bites",
    "lupus_connective_tissue",
    "melanocytic_nevi",
    "melanoma",
    "nail_diseases",
    "pigmentation_disorders",
    "psoriasis_lichen_planus",
    "seborrheic_keratosis",
    "systemic_disease",
    "unknown",
    "urticaria_hives",
    "vascular_lesions",
    "vasculitis",
    "warts_molluscum_viral"
]


# Load model
IMAGE_MODEL_PATH = "diseaseimage/checkpoints/Best.pt"

image_model = models.efficientnet_b0(weights=None)
image_model.classifier[1] = torch.nn.Linear(image_model.classifier[1].in_features, NUM_CLASSES)
image_model.load_state_dict(torch.load(IMAGE_MODEL_PATH, map_location=DEVICE))
image_model.to(DEVICE).eval()

# Preprocessing
IMG_TRANSFORM = transforms.Compose([
    transforms.Resize((224,224)),
    transforms.ToTensor(),
    transforms.Normalize([0.485,0.456,0.406],[0.229,0.224,0.225])
])

# ============================
# IMAGE PREDICTION FUNCTION
# ============================
def predict_image(image_bytes):
    """
    Takes image bytes, returns a dict with:
    { "disease": str, "confidence": float }
    """
    image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
    img_tensor = IMG_TRANSFORM(image).unsqueeze(0).to(DEVICE)

    with torch.no_grad():
        outputs = image_model(img_tensor)
        probs = torch.softmax(outputs, dim=1)
        conf, idx = torch.max(probs, dim=1)

    disease_name = CLASS_NAMES[idx.item()]
    confidence = conf.item()

    return {"disease": disease_name, "confidence": confidence}
