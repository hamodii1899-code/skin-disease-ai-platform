from flask import Flask, jsonify
from finetune import fine_tune, has_new_data, get_latest_weights_path
import os

app = Flask(__name__)

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
TRAIN_DIR = os.path.join(BASE_DIR, "balanced_dataset", "train")


@app.route("/ai/fine-tune", methods=["POST"])
def trigger_finetuning():
    if not os.path.exists(TRAIN_DIR):
        return jsonify({
            "status": "error",
            "message": "Training dataset folder not found",
            "weights_path": get_latest_weights_path()
        }), 400

    has_new, _ = has_new_data()
    if not has_new:
        return jsonify({
            "status": "skipped",
            "message": "No new training data found",
            "weights_path": get_latest_weights_path()
        }), 200

    try:
        new_weights = fine_tune()
    except Exception:
        return jsonify({
            "status": "error",
            "message": "Fine-tuning failed",
            "weights_path": get_latest_weights_path()
        }), 500

    return jsonify({
        "status": "success",
        "message": "Model fine-tuned successfully",
        "weights_path": new_weights
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8002, debug=True)
