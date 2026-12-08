const mongoose = require("mongoose");

const ImageSchema = new mongoose.Schema({
    url: { type: String, required: true }, // Local image path
    post: { type: mongoose.Schema.Types.ObjectId, ref: "Post", required: true }, // Reference to the post
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model("Image", ImageSchema);
