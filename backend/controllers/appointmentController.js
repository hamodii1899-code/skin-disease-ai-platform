const mongoose = require("mongoose");
const Appointment = require("../models/Appointment");
const Clinic = require("../models/Clinic");
const sendResponse = require("../utils/responseHandler");

// Patients can request an appointment with a doctor's clinic
exports.createAppointment = async (req, res) => {
    try {
        if (req.user.role !== "patient") {
            return sendResponse(res, 403, false, "Only patients can book appointments");
        }

        const { clinicId, appointmentDate, symptoms = "" } = req.body;
        if (!clinicId || !mongoose.Types.ObjectId.isValid(clinicId)) {
            return sendResponse(res, 400, false, "Invalid clinic ID");
        }

        const clinic = await Clinic.findById(clinicId);
        if (!clinic) {
            return sendResponse(res, 404, false, "Clinic not found");
        }

        const parsedDate = new Date(appointmentDate);
        if (Number.isNaN(parsedDate.getTime())) {
            return sendResponse(res, 400, false, "Invalid appointment date");
        }

        const appointment = new Appointment({
            clinic: clinic._id,
            doctor: clinic.doctor,
            patient: req.user.id,
            appointmentDate: parsedDate,
            symptoms,
        });

        await appointment.save();
        await appointment.populate([
            { path: "clinic", select: "name address contactNumber" },
            { path: "doctor", select: "name email" },
        ]);

        sendResponse(res, 201, true, "Appointment request submitted", appointment);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Patients can view their appointment requests
exports.getMyAppointments = async (req, res) => {
    try {
        if (req.user.role !== "patient") {
            return sendResponse(res, 403, false, "Only patients can view their appointments");
        }

        const appointments = await Appointment.find({ patient: req.user.id })
            .populate("clinic", "name address contactNumber")
            .populate("doctor", "name email")
            .sort({ appointmentDate: -1 });

        sendResponse(res, 200, true, "Appointments retrieved successfully", appointments);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Doctors can view appointment requests for their clinic(s)
exports.getDoctorAppointments = async (req, res) => {
    try {
        if (req.user.role !== "doctor") {
            return sendResponse(res, 403, false, "Only doctors can view these appointments");
        }

        const { status } = req.query;
        const filter = { doctor: req.user.id };
        if (status && ["pending", "accepted", "declined", "cancelled"].includes(status)) {
            filter.status = status;
        }

        const appointments = await Appointment.find(filter)
            .populate("clinic", "name address contactNumber")
            .populate("patient", "name email")
            .sort({ appointmentDate: 1 });

        sendResponse(res, 200, true, "Appointments retrieved successfully", appointments);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Doctors can accept or decline an appointment
exports.respondToAppointment = async (req, res) => {
    try {
        if (req.user.role !== "doctor") {
            return sendResponse(res, 403, false, "Only doctors can respond to appointments");
        }

        const { appointmentId, status, notes = "" } = req.body;
        if (!appointmentId || !mongoose.Types.ObjectId.isValid(appointmentId)) {
            return sendResponse(res, 400, false, "Invalid appointment ID");
        }

        if (!["accepted", "declined"].includes(status)) {
            return sendResponse(res, 400, false, "Status must be accepted or declined");
        }

        const appointment = await Appointment.findById(appointmentId);
        if (!appointment) {
            return sendResponse(res, 404, false, "Appointment not found");
        }

        if (appointment.doctor.toString() !== req.user.id) {
            return sendResponse(res, 403, false, "You can only respond to your appointments");
        }

        if (appointment.status === status) {
            return sendResponse(res, 200, true, "Appointment already has this status", appointment);
        }

        appointment.status = status;
        appointment.notes = notes;
        await appointment.save();

        sendResponse(res, 200, true, "Appointment updated successfully", appointment);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};
