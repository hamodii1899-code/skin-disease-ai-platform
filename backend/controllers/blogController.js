const mongoose = require("mongoose");
const Blog = require("../models/Blog");
const sendResponse = require("../utils/responseHandler");

const normalizeStringArray = (value) => {
    if (!value) return [];
    if (Array.isArray(value)) return value.map(v => String(v).trim()).filter(Boolean);

    if (typeof value === "string") {
        const trimmed = value.trim();
        if (!trimmed) return [];

        // If the client sent a stringified array, parse it.
        if (trimmed.startsWith("[") && trimmed.endsWith("]")) {
            try {
                const parsed = JSON.parse(trimmed);
                if (Array.isArray(parsed)) return parsed.map(v => String(v).trim()).filter(Boolean);
            } catch (_) {
                // fall back to splitting
            }
        }

        // Otherwise treat it as comma-separated.
        return trimmed.split(",").map(v => v.trim()).filter(Boolean);
    }

    return [];
};

const imagePathFromUrlOrPath = (value) => {
    if (!value) return null;
    const asString = String(value).trim();
    if (!asString) return null;

    // Accept either `uploads/...` or a full URL that ends with `/uploads/...`
    const idx = asString.indexOf("uploads/");
    if (idx === -1) return null;

    const extracted = asString.slice(idx).replace(/^\/+/, "");
    if (!extracted.startsWith("uploads/")) return null;
    return extracted;
};

const toBlogDto = (req, blog) => {
    const fullImageUrls = (blog.images || []).map(img =>
        `${req.protocol}://${req.get("host")}/${img}`
    );

    const createdBy = blog.createdBy && typeof blog.createdBy === "object"
        ? {
            _id: blog.createdBy._id,
            name: blog.createdBy.name,
            email: blog.createdBy.email,
            role: blog.createdBy.role,
        }
        : blog.createdBy;

    return {
        _id: blog._id,
        name: blog.name,
        images: fullImageUrls,
        description: blog.description,
        symptoms: blog.symptoms,
        treatment: blog.treatment,
        // Blog author (doctor)
        doctor: createdBy,
        // Backward-compatible key
        createdBy,
        createdAt: blog.createdAt,
        updatedAt: blog.updatedAt,
    };
};

// Add New Disease (doctor-only)
exports.createDisease = async (req, res) => {
    try {
        if (req.user.role !== "doctor") {
            return sendResponse(res, 403, false, "Only doctors can create disease blogs");
        }

        const { name, description, symptoms, treatment } = req.body;

        if (!name || !description || !symptoms || !treatment) {
            return sendResponse(res, 400, false, "All fields are required");
        }

        const parsedSymptoms = normalizeStringArray(symptoms);
        if (parsedSymptoms.length === 0) {
            return sendResponse(res, 400, false, "Symptoms must be a non-empty list");
        }

        const imagePaths = (req.files && req.files.length > 0)
            ? req.files.map(file => `uploads/diseases/${file.filename}`)
            : [];

        if (imagePaths.length === 0) {
            return sendResponse(res, 400, false, "Please upload at least 1 image");
        }

        const newBlog = new Blog({
            name,
            description,
            symptoms: parsedSymptoms,
            treatment,
            images: imagePaths,
            createdBy: req.user.id,
            updatedBy: req.user.id,
        });

        await newBlog.save();

        const populated = await Blog.findById(newBlog._id).populate("createdBy", "name email role");
        return sendResponse(res, 201, true, "Blog created successfully", toBlogDto(req, populated));
    } catch (err) {
        return sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Public explore: list diseases (pagination)
exports.getAllDiseases = async (req, res) => {
    try {
        const page = parseInt(req.query.page || req.body.page || 1, 10) || 1;
        const limit = Math.min(parseInt(req.query.limit || req.body.limit || 10, 10) || 10, 50);

        const blogs = await Blog.find()
            .populate("createdBy", "name email role")
            .skip((page - 1) * limit)
            .limit(limit);

        const totalBlogs = await Blog.countDocuments();
        const blogDtos = blogs.map(blog => toBlogDto(req, blog));

        return sendResponse(res, 200, true, "Blogs retrieved successfully", {
            blogs: blogDtos,
            // Backward-compatible key (older clients may still expect `diseases`)
            diseases: blogDtos,
            totalPages: Math.ceil(totalBlogs / limit),
            currentPage: page,
        });
    } catch (err) {
        return sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Public explore: get one disease by id
exports.getDiseaseById = async (req, res) => {
    try {
        const diseaseId = req.params.diseaseId || req.body.diseaseId || req.body.id;

        if (!mongoose.Types.ObjectId.isValid(diseaseId)) {
            return sendResponse(res, 400, false, "Invalid disease ID");
        }

        const blog = await Blog.findById(diseaseId).populate("createdBy", "name email role");
        if (!blog) {
            return sendResponse(res, 404, false, "Disease not found");
        }

        return sendResponse(res, 200, true, "Blog retrieved successfully", toBlogDto(req, blog));
    } catch (err) {
        return sendResponse(res, 500, false, "Server error", err.message);
    }
};

// Update Disease (doctor-only)
exports.updateDisease = async (req, res) => {
    try {
        if (req.user.role !== "doctor") {
            return sendResponse(res, 403, false, "Only doctors can update disease blogs");
        }

        const diseaseId = req.params.diseaseId || req.body.diseaseId || req.body.id;
        if (!mongoose.Types.ObjectId.isValid(diseaseId)) {
            return sendResponse(res, 400, false, "Invalid disease ID");
        }

        const blog = await Blog.findById(diseaseId);
        if (!blog) {
            return sendResponse(res, 404, false, "Disease not found");
        }

        const { name, description, symptoms, treatment } = req.body;

        if (name !== undefined) blog.name = name;
        if (description !== undefined) blog.description = description;
        if (treatment !== undefined) blog.treatment = treatment;

        if (symptoms !== undefined) {
            const parsedSymptoms = normalizeStringArray(symptoms);
            if (parsedSymptoms.length === 0) {
                return sendResponse(res, 400, false, "Symptoms must be a non-empty list");
            }
            blog.symptoms = parsedSymptoms;
        }

        const keepImagesRaw = req.body.keepImages ?? req.body.images;
        const keepImages = normalizeStringArray(keepImagesRaw)
            .map(imagePathFromUrlOrPath)
            .filter(Boolean);

        const uploadedImages = (req.files && req.files.length > 0)
            ? req.files.map(file => `uploads/diseases/${file.filename}`)
            : [];

        const replaceImages = req.body.replaceImages === true || req.body.replaceImages === "true";

        if (replaceImages) {
            blog.images = uploadedImages;
        } else if (keepImages.length > 0 || uploadedImages.length > 0) {
            blog.images = [...keepImages, ...uploadedImages];
        }

        if (!blog.images || blog.images.length === 0) {
            return sendResponse(res, 400, false, "Disease must have at least 1 image");
        }

        blog.updatedBy = req.user.id;
        await blog.save();

        const populated = await Blog.findById(blog._id).populate("createdBy", "name email role");
        return sendResponse(res, 200, true, "Blog updated successfully", toBlogDto(req, populated));
    } catch (err) {
        return sendResponse(res, 500, false, "Server error", err.message);
    }
};
