const User = require("../models/User");
const sendResponse = require("../utils/responseHandler");
const bcrypt = require("bcryptjs");

// 🔹 Get User Profile
exports.getProfile = async (req, res) => {
    try {
        const user = await User.findById(req.user.id).select("-password");
        if (!user) {
            return sendResponse(res, 404, false, "User not found");
        }

        sendResponse(res, 200, true, "Profile fetched successfully", user);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Update User Profile
exports.updateProfile = async (req, res) => {
    try {
        const { name, email, password } = req.body;
        const user = await User.findById(req.user.id);

        if (!user) {
            return sendResponse(res, 404, false, "User not found");
        }

        if (name) user.name = name;
        if (email) user.email = email;

        if (password) {
            const salt = await bcrypt.genSalt(10);
            user.password = await bcrypt.hash(password, salt);
        }

        await user.save();
        sendResponse(res, 200, true, "Profile updated successfully", user);
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};
