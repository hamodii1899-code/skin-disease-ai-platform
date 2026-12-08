const express = require("express");
const { getProfile, updateProfile } = require("../controllers/profileController");
const { authMiddleware } = require("../middlewares/authMiddleware");

const router = express.Router();

// 🔹 Get Profile (Authenticated Users)
router.get("/", authMiddleware, getProfile);

// 🔹 Update Profile (Authenticated Users)
router.post("/", authMiddleware, updateProfile);


module.exports = router;
