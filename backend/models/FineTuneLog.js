const mongoose = require("mongoose");

const FineTuneLogSchema = new mongoose.Schema({
    status: { type: String, enum: ["success", "failed", "skipped"], required: true },
    triggeredBy: { type: String, enum: ["scheduler", "manual"], required: true },
    reason: { type: String, default: null },
    newDataCount: { type: Number, default: 0 },
    weightsPath: { type: String, default: null },
    response: { type: mongoose.Schema.Types.Mixed, default: null },
    error: { type: String, default: null },
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model("FineTuneLog", FineTuneLogSchema);
