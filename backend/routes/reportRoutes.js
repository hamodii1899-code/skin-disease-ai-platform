const express = require("express");
const { reportPost, getAllReports } = require("../controllers/reportController");
const {authMiddleware} = require("../middlewares/authMiddleware");

const router = express.Router();

// 🔹 Report a post (Users & doctors can report)
router.post("/", authMiddleware, reportPost);

// 🔹 Get all reports (For monitoring purposes)
router.get("/", authMiddleware, getAllReports);

module.exports = router;
