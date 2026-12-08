const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const User = require("../models/User");
const sendResponse = require("../utils/responseHandler");

const isValidEmail = (email) => {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
};

const isValidPassword = (password) => {
    return password.length >= 8 && /[A-Z]/.test(password) && /\d/.test(password);
};

// 🔹 Register a New User
exports.register = async (req, res) => {
    try {
        const { name, email, password, role, medicalLicense } = req.body;

        // 🔹 Validate user role
        if (!["patient", "doctor"].includes(role)) {
            return sendResponse(res, 400, false, "Invalid user role");
        }

        // 🔹 Medical license required for doctors
        if (role === "doctor" && !medicalLicense) {
            return sendResponse(res, 400, false, "Medical license is required for doctors");
        }

        // 🔹 Check email format
        if (!isValidEmail(email)) {
            return sendResponse(res, 400, false, "Invalid email format");
        }

        // 🔹 Check password strength
        if (!isValidPassword(password)) {
            return sendResponse(res, 400, false, "Password must be at least 8 characters long, contain one uppercase letter and one number");
        }

        // 🔹 Check if email is already in use
        let user = await User.findOne({ email });
        if (user) return sendResponse(res, 400, false, "Email already in use");

        // 🔹 Hash password
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        // 🔹 Create user
        user = new User({
            name,
            email,
            password: hashedPassword,
            role,
            medicalLicense: role === "doctor" ? medicalLicense : undefined
        });

        await user.save();

        const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: "7d" });

        sendResponse(res, 201, true, "User registered successfully",{name:user.name,role: user.role ,token});
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

// 🔹 Login User
exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;

        // 🔹 Validate email format
        if (!isValidEmail(email)) {
            return sendResponse(res, 400, false, "Invalid email format");
        }

        const user = await User.findOne({ email });
        if (!user) return sendResponse(res, 400, false, "Invalid email or password");

        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) return sendResponse(res, 400, false, "Invalid email or password");

        const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: "7d" });

        sendResponse(res, 200, true, "Login successful",{name:user.name,role: user.role ,token });
    } catch (err) {
        sendResponse(res, 500, false, "Server error", err.message);
    }
};

