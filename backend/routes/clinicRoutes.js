const express = require("express");
const {
    upsertClinic,
    getMyClinic,
    getClinicByDoctor,
    getAllClinics,
} = require("../controllers/clinicController");
const { authMiddleware } = require("../middlewares/authMiddleware");

const router = express.Router();

// Doctors create or update their clinic profile
router.post("/upsert", authMiddleware, upsertClinic);

// Doctors fetch their clinic info
router.get("/me", authMiddleware, getMyClinic);

// Patients browse all clinics
router.get("/all", authMiddleware, getAllClinics);

// Patients fetch clinic info for a specific doctor
router.post("/by-doctor", authMiddleware, getClinicByDoctor);

module.exports = router;
