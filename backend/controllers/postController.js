const fs = require("fs");
const path = require("path");
const axios = require("axios");
const mongoose = require("mongoose");
const Post = require("../models/Post");
const Image = require("../models/Image");
const Comment = require("../models/Comment");
const Report = require("../models/Report");
const sendResponse = require("../utils/responseHandler");
const { detectBloodInImage } = require("../services/bloodDetection.service");

// 🔹 Send Image to AI for Disease Classification
const FormData = require("form-data");

const classifyDisease = async (imagePath, description = "") => {
    try {
        const form = new FormData();
        form.append("text", typeof description === "string" ? description : "");
        form.append("image", fs.createReadStream(imagePath));

        const response = await axios.post(
            "http://localhost:8001/predict",
            form,
            {
                headers: form.getHeaders(),
                maxBodyLength: Infinity,
                maxContentLength: Infinity,
                timeout: 30000,
            }
        );

        const disease = response?.data?.final_disease;
        const confidence = response?.data?.confidence;

        // 🔴 شرط الثقة
        if (
            typeof confidence !== "number" ||
            confidence < 0.65 ||
            typeof disease !== "string" ||
            !disease.trim()
        ) {
            return "Unknown";
        }

        return disease.trim();

    } catch (error) {
        console.error("AI classification failed:", error.message);
        return "Unknown";
    }
};



exports.createPost = async (req, res) => {
    try {
        if (req.user.role !== "patient") {
            return sendResponse(res, 403, false, "Unauthorized: Only patients can create posts");
        }

        if (!req.file) {
            return sendResponse(res, 400, false, "Image is required");
        }

        const description =
            typeof req.body.description === "string"
                ? req.body.description
                : (typeof req.body.text === "string" ? req.body.text : "");
        const imagePath = req.file.path;

        // AI Classification & Blood Detection
        const [predictedDisease, isBloody] = await Promise.all([
            classifyDisease(imagePath, description),
            detectBloodInImage(imagePath)
        ]);
        console.log(req.file);

        // Create Post
        const post = new Post({
            user: req.user.id,
            description,
            disease: predictedDisease || "Unknown",
            isBloody
        });
        await post.save();

        // 🔹 Save Image
        const image = new Image({
            url: imagePath,
            post: post._id
        });
        await image.save();

        // 🔹 Link Image to Post
        post.images.push(image._id);
        await post.save();
        sendResponse(res, 201, true, "Post created successfully", post);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};
// 🔹 Get All Posts (Filtered by Disease & Paginated)
exports.getAllPosts = async (req, res) => {
    try {
        const { page = 1 } = req.body; // ✅ فقط page في body
        const limit = 100; // ✅ ثابت

        const posts = await Post.find()
            .populate("user", "name")
            .populate("images", "url")
            .skip((page - 1) * limit)
            .limit(limit);

        // 🔹 تحويل المسارات إلى روابط كاملة
        posts.forEach(post => {
            post.images.forEach(image => {
                image.url = `${req.protocol}://${req.get("host")}/uploads/posts/${path.basename(image.url)}`;
            });
        });

        const totalPosts = await Post.countDocuments();

        // 🔹 تنسيق الرسبونس ليكون بسيط
        const formattedPosts = posts.map(post => ({
            postId: post._id,
            userName: post.user.name,
            description: post.description,
            disease: {
                name: post.disease || "Unknown",
                description: ""
            },
            image: post.images.length > 0 ? post.images[0].url : null,
            isBloody: post.isBloody,
            createdAt: post.createdAt
        }));

        sendResponse(res, 200, true, "Posts retrieved successfully", {
            posts: formattedPosts,
            totalPages: Math.ceil(totalPosts / limit),
            currentPage: parseInt(page),
        });

    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Get a Single Post by ID
exports.getPostById = async (req, res) => {
    try {
        const { postId } = req.body;

        // 🔹 Validate postId
        if (!postId || !mongoose.Types.ObjectId.isValid(postId)) {
            return sendResponse(res, 400, false, "Invalid or missing postId");
        }

        const post = await Post.findById(postId)
            .populate("user", "name")
            .populate("images", "url");

        if (!post) {
            return sendResponse(res, 404, false, "Post not found");
        }

        // 🔹 Convert first image to full URL
        const firstImage = post.images.length > 0
            ? `${req.protocol}://${req.get("host")}/uploads/${path.basename(post.images[0].url)}`
            : null;

        // 🔹 Format response
        const formattedPost = {
            postId: post._id,
            userName: post.user.name,
            image: firstImage,
            description: post.description,
            disease: {
                name: post.disease || "Unknown",
                description: ""
            },
            isBloody: post.isBloody,
            createdAt: post.createdAt
        };

        sendResponse(res, 200, true, "Post retrieved successfully", formattedPost);

    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Update Post (Only Description, Not Image or Disease)
exports.updatePost = async (req, res) => {
    try {
        const { postId, description } = req.body;  // 🔹 From body
        if (!mongoose.Types.ObjectId.isValid(postId)) {
            return sendResponse(res, 400, false, "Invalid post ID");
        }

        const post = await Post.findById(postId);
        if (!post) return sendResponse(res, 404, false, "Post not found");
        if (post.user.toString() !== req.user.id) {
            return sendResponse(res, 403, false, "Unauthorized: You can only update your own posts");
        }

        if (description) post.description = description;
        await post.save();

        sendResponse(res, 200, true, "Post updated successfully");
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};


// 🔹 Delete Post (Removes Post & Associated Images)
exports.deletePost = async (req, res) => {
    try {
        const { postId } = req.body;

        if (!mongoose.Types.ObjectId.isValid(postId)) {
            return sendResponse(res, 400, false, "Invalid post ID");
        }

        const post = await Post.findById(postId);
        if (!post) return sendResponse(res, 404, false, "Post not found");

        if (post.user.toString() !== req.user.id) {
            return sendResponse(res, 403, false, "Unauthorized: You can only delete your own posts");
        }

        // 🔹 Delete images from uploads/ and DB
        const images = await Image.find({ post: post._id });
        images.forEach(image => {
            if (fs.existsSync(image.url)) {
                fs.unlinkSync(image.url);
            }
        });
        await Image.deleteMany({ post: post._id });

        // 🔹 Delete comments related to the post
        await Comment.deleteMany({ post: post._id });

        // 🔹 Delete reports related to the post
        await Report.deleteMany({ post: post._id });

        // 🔹 Delete the post itself
        await post.deleteOne();

        sendResponse(res, 200, true, "Post, images, comments, and reports deleted successfully");

    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Get User's Post History (with Optional Disease Filter)
exports.getMyPosts = async (req, res) => {
    try {
        const { page = 1 } = req.body;
        const limit = 10;

        const posts = await Post.find({ user: req.user.id })
            .populate("images", "url")
            .sort({ createdAt: -1 })
            .skip((page - 1) * limit)
            .limit(limit);

        const formattedPosts = posts.map(post => {
            const firstImage = post.images.length > 0
                ? `${req.protocol}://${req.get("host")}/uploads/posts/${path.basename(post.images[0].url)}`
                : null;

            return {
                postId: post._id,
                image: firstImage,
                description: post.description,
                disease: {
                    name: post.disease || "Unknown",
                    description: "",
                },
                isBloody: post.isBloody,
                createdAt: post.createdAt
            };
        });

        const totalPosts = await Post.countDocuments({ user: req.user.id });

        sendResponse(res, 200, true, "Your posts retrieved successfully", {
            posts: formattedPosts,
            totalPages: Math.ceil(totalPosts / limit),
            currentPage: parseInt(page),
        });
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};
















