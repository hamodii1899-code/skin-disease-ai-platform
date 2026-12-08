const Comment = require("../models/Comment");
const Post = require("../models/Post");
const sendResponse = require("../utils/responseHandler");
const isToxicComment = require("../utils/isToxicComment");
const { analyzeCommentToxicity } = require("../services/toxicComment.service");
const mongoose = require("mongoose");

// 🔹 Create Comment (all authenticated users)
exports.createComment = async (req, res) => {
    try {
        const { postId, text } = req.body;

        if (!mongoose.Types.ObjectId.isValid(postId)) {
            return sendResponse(res, 400, false, "Invalid post ID");
        }

        if (!text || typeof text !== "string" || !text.trim()) {
            return sendResponse(res, 400, false, "Comment text is required");
        }

        const post = await Post.findById(postId);
        if (!post) {
            return sendResponse(res, 404, false, "Post not found");
        }

        const analysis = await analyzeCommentToxicity(text);
        if (isToxicComment(analysis.labels)) {
            return sendResponse(
                res,
                400,
                false,
                "Comment rejected due to toxic content",
                { labels: analysis.labels }
            );
        }

        const comment = new Comment({
            post: postId,
            user: req.user.id,
            text,
        });

        await comment.save();
        await comment.populate("user", "name role");

        sendResponse(res, 201, true, "Comment added successfully", comment);
    } catch (err) {
        const statusCode = err.statusCode || 500;
        const message = statusCode === 500 ? "Server error" : err.message;
        const details = statusCode === 500 ? err.message : null;
        sendResponse(res, statusCode, false, message, details);
    }
};

// 🔹 Get Comments for a Post (paginated, limit = 10)
exports.getCommentsByPost = async (req, res) => {
    try {
        const { postId, page = 1 } = req.body;
        const limit = 10;

        if (!mongoose.Types.ObjectId.isValid(postId)) {
            return sendResponse(res, 400, false, "Invalid post ID");
        }

        const comments = await Comment.find({ post: postId })
            .populate("user", "name role")
            .populate("user", "name role")
            .sort({ createdAt: -1 })
            .skip((page - 1) * limit)
            .limit(limit);

        const total = await Comment.countDocuments({ post: postId });

        sendResponse(res, 200, true, "Comments retrieved successfully", {
            comments,
            totalPages: Math.ceil(total / limit),
            currentPage: parseInt(page),
        });
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Update Comment (Only owner)
exports.updateComment = async (req, res) => {
    try {
        const { commentId, text } = req.body;

        if (!mongoose.Types.ObjectId.isValid(commentId)) {
            return sendResponse(res, 400, false, "Invalid comment ID");
        }

        const comment = await Comment.findById(commentId);
        if (!comment) {
            return sendResponse(res, 404, false, "Comment not found");
        }

        if (comment.user.toString() !== req.user.id) {
            return sendResponse(res, 403, false, "Unauthorized: You can only edit your own comments");
        }

        comment.text = text || comment.text;
        await comment.save();

        sendResponse(res, 200, true, "Comment updated successfully", comment);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Delete Comment (Only owner)
exports.deleteComment = async (req, res) => {
    try {
        const { commentId } = req.body;

        if (!mongoose.Types.ObjectId.isValid(commentId)) {
            return sendResponse(res, 400, false, "Invalid comment ID");
        }

        const comment = await Comment.findById(commentId);
        if (!comment) {
            return sendResponse(res, 404, false, "Comment not found");
        }

        if (comment.user.toString() !== req.user.id) {
            return sendResponse(res, 403, false, "Unauthorized: You can only delete your own comments");
        }

        await comment.deleteOne();
        sendResponse(res, 200, true, "Comment deleted successfully");
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};
