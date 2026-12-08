const express = require("express");
const {
  createComment,
  getCommentsByPost,
  updateComment,
  deleteComment,
} = require("../controllers/commentController");
const { authMiddleware } = require("../middlewares/authMiddleware");

const router = express.Router();

// 🔹 Create Comment (Only doctors)
router.post("/create", authMiddleware, createComment);

// 🔹 Get All Comments for a Post (paginated with limit = 10)
router.post("/all", authMiddleware, getCommentsByPost);

// 🔹 Update Comment (Only owner)
router.post("/update", authMiddleware, updateComment);

// 🔹 Delete Comment (Only owner)
router.post("/delete", authMiddleware, deleteComment);

module.exports = router;
