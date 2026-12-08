const express = require("express");
const { 
    createPost, 
    getAllPosts, 
    getPostById, 
    updatePost, 
    deletePost,
    getMyPosts
} = require("../controllers/postController");
const { submitFeedback } = require("../controllers/feedback.controller");
const { authMiddleware } = require("../middlewares/authMiddleware");
const {uploadPostImage} = require("../config/multer");

const router = express.Router();

// 🔹 Create Post (Only Patients)
router.post("/", authMiddleware, uploadPostImage.single("image"), createPost);

// 🔹 Get all posts (filtered & paginated) - body
router.post("/all", authMiddleware, getAllPosts);

// 🔹 Get a single post - body
router.post("/get", authMiddleware, getPostById);

// 🔹 Update post - body
router.post("/update", authMiddleware, updatePost);

// 🔹 Delete post - body
router.post("/delete", authMiddleware, deletePost);

router.post("/:postId/feedback", authMiddleware, submitFeedback);

// 
router.get("/my-posts", authMiddleware, getMyPosts);

module.exports = router;
