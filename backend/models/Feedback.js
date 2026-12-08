const mongoose = require("mongoose");

const FeedbackSchema = new mongoose.Schema({
    post: { type: mongoose.Schema.Types.ObjectId, ref: "Post", required: true },
    doctor: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
    isCorrect: { type: Boolean, required: true },
    originalDisease: { type: String, required: true },
    correctedDisease: { type: String, default: null },
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model("Feedback", FeedbackSchema);
