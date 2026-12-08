const mongoose = require("mongoose");
const Post = require("../models/Post");
const Image = require("../models/Image");
const Feedback = require("../models/Feedback");
const sendResponse = require("../utils/responseHandler");
const { copyImageToDataset, validateDiseaseLabel } = require("../services/dataset.service");

const parseIsCorrect = (value) => {
    if (typeof value === "boolean") return value;
    if (typeof value === "string") {
        const normalized = value.trim().toLowerCase();
        if (normalized === "true") return true;
        if (normalized === "false") return false;
    }
    return null;
};

exports.submitFeedback = async (req, res) => {
    try {
        if (req.user.role !== "doctor") {
            return sendResponse(res, 403, false, "Unauthorized: Only doctors can submit feedback");
        }

        const { postId } = req.params;
        if (!postId || !mongoose.Types.ObjectId.isValid(postId)) {
            return sendResponse(res, 400, false, "Invalid post ID");
        }

        const isCorrect = parseIsCorrect(req.body.isCorrect);
        if (isCorrect === null) {
            return sendResponse(res, 400, false, "Invalid isCorrect value");
        }

        const post = await Post.findById(postId);
        if (!post) {
            return sendResponse(res, 404, false, "Post not found");
        }

        const originalDisease = post.disease || "Unknown";
        let correctedDisease = null;

        if (!isCorrect) {
            if (typeof req.body.correctDisease !== "string" || !req.body.correctDisease.trim()) {
                return sendResponse(res, 400, false, "Correct disease is required");
            }
            correctedDisease = req.body.correctDisease.trim();
            if (correctedDisease === originalDisease) {
                return sendResponse(res, 400, false, "Correct disease must differ from original disease");
            }
            await validateDiseaseLabel(correctedDisease);
        }

        const feedback = await Feedback.create({
            post: post._id,
            doctor: req.user.id,
            isCorrect,
            originalDisease,
            correctedDisease
        });

        if (!isCorrect) {
            const image = await Image.findOne({ post: post._id }).sort({ createdAt: 1 });
            if (!image || !image.url) {
                return sendResponse(res, 400, false, "Post image not found");
            }

            await copyImageToDataset(image.url, correctedDisease);
            post.disease = correctedDisease;
            await post.save();
        }

        return sendResponse(res, 201, true, "Feedback submitted successfully", { feedbackId: feedback._id });
    } catch (err) {
        if (err.message === "Invalid disease label") {
            return sendResponse(res, 400, false, "Invalid disease label");
        }
        if (err.message === "Dataset directory not found") {
            return sendResponse(res, 500, false, "Dataset directory not found");
        }
        if (err.message === "Image file not found") {
            return sendResponse(res, 400, false, "Image file not found");
        }
        return sendResponse(res, 500, false, "Server error", err.message);
    }
};
