const mongoose = require("mongoose");

const BlogSchema = new mongoose.Schema({
    name: { type: String, required: true, unique: true, trim: true },
    images: { type: [{ type: String }], default: [] }, // local paths under `uploads/`
    description: { type: String, required: true, trim: true },
    symptoms: { type: [{ type: String }], default: [] },
    treatment: { type: String, required: true, trim: true },

    // Blog-like metadata (optional, but enabled for doctor-authored entries)
    createdBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", default: null },
    updatedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", default: null },
}, { timestamps: true });

// Keep the same MongoDB collection name to avoid breaking existing deployments
module.exports = mongoose.model("Blog", BlogSchema, "diseases");
