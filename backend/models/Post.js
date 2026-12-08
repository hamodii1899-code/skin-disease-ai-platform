const mongoose = require("mongoose");

const PostSchema = new mongoose.Schema({
    user: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true }, // The user who created the post
    images: [{ type: mongoose.Schema.Types.ObjectId, ref: "Image" }], // Reference to images
    description: { type: String, required: true }, // Post description
    disease: { type: String, required: true, default: "Unknown" }, // AI-detected disease name returned by the model
    isBloody: { type: Boolean, default: false }, // Whether the AI marked the image as containing blood
    createdAt: { type: Date, default: Date.now } // Timestamp of post creation
});

module.exports = mongoose.model("Post", PostSchema);
