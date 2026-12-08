const mongoose = require("mongoose");

const AppointmentSchema = new mongoose.Schema(
    {
        clinic: {
            type: mongoose.Schema.Types.ObjectId,
            ref: "Clinic",
            required: true,
        },
        doctor: {
            type: mongoose.Schema.Types.ObjectId,
            ref: "User",
            required: true,
        },
        patient: {
            type: mongoose.Schema.Types.ObjectId,
            ref: "User",
            required: true,
        },
        appointmentDate: { type: Date, required: true },
        symptoms: { type: String, default: "" },
        status: {
            type: String,
            enum: ["pending", "accepted", "declined", "cancelled"],
            default: "pending",
        },
        notes: { type: String, default: "" },
    },
    { timestamps: true }
);

module.exports = mongoose.model("Appointment", AppointmentSchema);
