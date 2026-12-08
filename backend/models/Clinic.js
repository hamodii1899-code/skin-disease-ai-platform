const mongoose = require("mongoose");

const ClinicSchema = new mongoose.Schema(
    {
        doctor: {
            type: mongoose.Schema.Types.ObjectId,
            ref: "User",
            required: true,
            unique: true,
        },
        name: { type: String, required: true, trim: true },
        address: { type: String, required: true, trim: true },
        contactNumber: { type: String, required: true, trim: true },
        workingDays: [{ type: String }],
        workingHours: { type: String, default: "" },
        description: { type: String, default: "" },
    },
    { timestamps: true }
);

module.exports = mongoose.model("Clinic", ClinicSchema);
