const mongoose = require("mongoose");
const Clinic = require("../models/Clinic");
const sendResponse = require("../utils/responseHandler");

// Create or update the clinic for a doctor
exports.upsertClinic = async (req, res) => {
    try {
        if (req.user.role !== "doctor") {
            return sendResponse(res, 403, false, "Only doctors can manage clinics");
        }

        const {
            name,
            address,
            contactNumber,
            workingDays = [],
            workingHours = "",
            description = "",
        } = req.body;

        if (!name || !address || !contactNumber) {
            return sendResponse(res, 400, false, "Name, address, and contact number are required");
        }

        const clinicData = {
            name,
            address,
            contactNumber,
            workingDays: Array.isArray(workingDays) ? workingDays : [],
            workingHours,
            description,
        };

        let clinic = await Clinic.findOne({ doctor: req.user.id });
        if (clinic) {
            Object.assign(clinic, clinicData);
            await clinic.save();
            return sendResponse(res, 200, true, "Clinic updated successfully", clinic);
        }

        clinic = new Clinic({
            doctor: req.user.id,
            ...clinicData,
        });
        await clinic.save();
        sendResponse(res, 201, true, "Clinic created successfully", clinic);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Retrieve clinic of currently authenticated doctor
exports.getMyClinic = async (req, res) => {
    try {
        if (req.user.role !== "doctor") {
            return sendResponse(res, 403, false, "Only doctors can view their clinic");
        }

        const clinic = await Clinic.findOne({ doctor: req.user.id });
        if (!clinic) {
            return sendResponse(res, 404, false, "Clinic not found");
        }

        sendResponse(res, 200, true, "Clinic retrieved successfully", clinic);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Retrieve clinic information for a specific doctor (for patients)
exports.getClinicByDoctor = async (req, res) => {
    try {
        const { doctorId } = req.body;
        if (!doctorId || !mongoose.Types.ObjectId.isValid(doctorId)) {
            return sendResponse(res, 400, false, "Invalid doctor ID");
        }

        const clinic = await Clinic.findOne({ doctor: doctorId }).populate("doctor", "name email role");
        if (!clinic) {
            return sendResponse(res, 404, false, "Clinic not found for this doctor");
        }

        sendResponse(res, 200, true, "Clinic retrieved successfully", clinic);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// List clinics with pagination for patients to browse
exports.getAllClinics = async (req, res) => {
    try {
        const page = parseInt(req.query.page, 10) || 1;
        const limit = 10;

        const clinics = await Clinic.find()
            .populate("doctor", "name email role")
            .skip((page - 1) * limit)
            .limit(limit);

        const total = await Clinic.countDocuments();

        sendResponse(res, 200, true, "Clinics retrieved successfully", {
            clinics,
            totalPages: Math.ceil(total / limit),
            currentPage: page,
        });
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};
