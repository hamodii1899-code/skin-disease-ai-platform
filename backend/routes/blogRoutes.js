const express = require("express");
const {
    createDisease,
    getAllDiseases,
    getDiseaseById,
    updateDisease,
} = require("../controllers/blogController");

const { authMiddleware } = require("../middlewares/authMiddleware");
const { uploadDiseaseImage } = require("../config/multer");

const router = express.Router();

// Doctor-only: create/update disease blog
router.post("/create", authMiddleware, uploadDiseaseImage.array("images", 5), createDisease);
router.put("/:diseaseId", authMiddleware, uploadDiseaseImage.array("images", 5), updateDisease);

// Backward-compatible explore routes (public)
router.get("/all", getAllDiseases);
router.post("/get-one", getDiseaseById);

// Public explore blog routes (recommended)
router.get("/", getAllDiseases);
router.get("/:diseaseId", getDiseaseById);

module.exports = router;
