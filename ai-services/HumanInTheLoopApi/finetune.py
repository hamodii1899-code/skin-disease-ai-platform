import torch
import torch.nn as nn
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader
import os
import json

DEVICE = "cuda" if torch.cuda.is_available() else "cpu"

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

DATASET_DIR = os.path.join(BASE_DIR, "balanced_dataset", "train")
OLD_WEIGHTS = os.path.join(BASE_DIR, "weights", "best.pt")
NEW_WEIGHTS = os.path.join(BASE_DIR, "weights", "best_after_feedback.pt")
STATE_FILE = os.path.join(BASE_DIR, "finetune_state.json")


def get_dataset_fingerprint():
    file_count = 0
    latest_mtime = 0
    for root, _, files in os.walk(DATASET_DIR):
        for name in files:
            file_path = os.path.join(root, name)
            try:
                stat = os.stat(file_path)
            except OSError:
                continue
            file_count += 1
            if stat.st_mtime > latest_mtime:
                latest_mtime = stat.st_mtime
    return {"file_count": file_count, "latest_mtime": latest_mtime}


def load_state():
    if not os.path.exists(STATE_FILE):
        return {}
    try:
        with open(STATE_FILE, "r") as f:
            return json.load(f)
    except Exception:
        return {}


def save_state(state):
    with open(STATE_FILE, "w") as f:
        json.dump(state, f)


def has_new_data():
    fingerprint = get_dataset_fingerprint()
    state = load_state()
    last_fingerprint = state.get("dataset_fingerprint")
    if last_fingerprint is None:
        return fingerprint["file_count"] > 0, fingerprint
    return fingerprint != last_fingerprint, fingerprint


def get_latest_weights_path():
    if os.path.exists(NEW_WEIGHTS):
        return NEW_WEIGHTS
    if os.path.exists(OLD_WEIGHTS):
        return OLD_WEIGHTS
    return None


def get_dataloader():
    tf = transforms.Compose([
        transforms.Resize((224, 224)),
        transforms.ToTensor(),
        transforms.Normalize(
            [0.485, 0.456, 0.406],
            [0.229, 0.224, 0.225]
        )
    ])

    ds = datasets.ImageFolder(DATASET_DIR, transform=tf)
    loader = DataLoader(ds, batch_size=16, shuffle=True)
    return loader, len(ds.classes)


def load_model(num_classes):
    model = models.efficientnet_b0(weights=None)
    model.classifier[1] = nn.Linear(
        model.classifier[1].in_features, num_classes
    )

    weights_path = get_latest_weights_path()
    if not weights_path:
        raise FileNotFoundError("No weights file found")
    model.load_state_dict(torch.load(weights_path, map_location=DEVICE))
    model.to(DEVICE)
    return model


def fine_tune():
    loader, num_classes = get_dataloader()
    model = load_model(num_classes)

    for p in model.features.parameters():
        p.requires_grad = False

    for p in model.features[-1].parameters():
        p.requires_grad = True

    for p in model.classifier.parameters():
        p.requires_grad = True

    optimizer = torch.optim.Adam(
        filter(lambda p: p.requires_grad, model.parameters()),
        lr=1e-5
    )

    criterion = nn.CrossEntropyLoss()

    model.train()
    for epoch in range(3):
        for x, y in loader:
            x, y = x.to(DEVICE), y.to(DEVICE)

            optimizer.zero_grad()
            loss = criterion(model(x), y)
            loss.backward()
            optimizer.step()

    torch.save(model.state_dict(), NEW_WEIGHTS)
    fingerprint = get_dataset_fingerprint()
    save_state({"dataset_fingerprint": fingerprint, "last_weights": NEW_WEIGHTS})
    return NEW_WEIGHTS
