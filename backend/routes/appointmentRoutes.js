const express = require("express");
const {
    createAppointment,
    getMyAppointments,
    getDoctorAppointments,
    respondToAppointment,
} = require("../controllers/appointmentController");
const { authMiddleware } = require("../middlewares/authMiddleware");

const router = express.Router();

// Patients request an appointment
router.post("/create", authMiddleware, createAppointment);

// Patients view their appointment requests
router.get("/my", authMiddleware, getMyAppointments);

// Doctors view appointments tied to their clinic
router.get("/doctor", authMiddleware, getDoctorAppointments);

// Doctors accept or decline an appointment
router.post("/respond", authMiddleware, respondToAppointment);

module.exports = router;
