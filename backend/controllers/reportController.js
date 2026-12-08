const Report = require("../models/Report");
const Post = require("../models/Post");
const Image = require("../models/Image");
const sendResponse = require("../utils/responseHandler");
const fs = require("fs");

// 🔹 Report a post (Only one report per user per post)
exports.reportPost = async (req, res) => {
    try {
        const { postId } = req.body;

        // Check if the user has already reported this post
        const existingReport = await Report.findOne({ post: postId, user: req.user.id });

        if (existingReport) {
            return sendResponse(res, 400, false, "You have already reported this post.");
        }

        // Create a new report
        const report = new Report({
            post: postId,
            user: req.user.id
        });

        await report.save();

        // 🔹 Count total reports for this post
        const reportCount = await Report.countDocuments({ post: postId });

        if (reportCount >= 10) {
            // 🔹 Retrieve post and associated images
            const post = await Post.findById(postId);
            const images = await Image.find({ post: postId });

            // 🔹 Delete images from local storage
            images.forEach((image) => {
                if (fs.existsSync(image.url)) {
                    fs.unlinkSync(image.url); // ❌ Remove image from uploads folder
                }
            });

            // 🔹 Remove images from the database
            await Image.deleteMany({ post: postId });

            // 🔹 Delete the post itself
            await Post.findByIdAndDelete(postId);

            // 🔹 Delete all reports associated with the post
            await Report.deleteMany({ post: postId });

            return sendResponse(res, 200, true, "Post has been deleted due to multiple reports.");
        }

        sendResponse(res, 201, true, "Report submitted successfully.");
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Retrieve all reports (Admin monitoring)
exports.getAllReports = async (req, res) => {
    try {
        const reports = await Report.find()
            .populate("post", "description disease")
            .populate("user", "name email role");

        sendResponse(res, 200, true, "Reports retrieved successfully", reports);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};
