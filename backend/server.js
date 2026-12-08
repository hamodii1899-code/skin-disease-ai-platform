require("dotenv").config();
const express = require("express");
const connectDB = require("./config/db");
const cors = require("cors");
const path = require("path");
const requestLogger = require("./middlewares/requestLogger");

// 🔹 Import Routes
const authRoutes = require("./routes/authRoutes");
const profileRoutes = require("./routes/profileRoutes");
const postRoutes = require("./routes/postRoutes");
const commentRoutes = require("./routes/commentRoutes");
const reportRoutes = require("./routes/reportRoutes");
const blogRoutes = require("./routes/blogRoutes");
const clinicRoutes = require("./routes/clinicRoutes");
const appointmentRoutes = require("./routes/appointmentRoutes");
const { startFineTuneScheduler } = require("./services/fineTuneScheduler");


const app = express();

// 🔹 Middleware
app.use(express.json());
app.use(cors());
app.use(requestLogger);

// 🔹 Connect to Database
connectDB();

// 🔹 Serve Static Files (Images from `uploads/`)
app.use("/uploads", express.static(path.join(__dirname, "uploads")));

// 🔹 Routes
app.get("/", (req, res) => {
    res.send("API is running...");
});

app.use("/api/auth", authRoutes);
app.use("/api/profile", profileRoutes);
app.use("/api/posts", postRoutes);
app.use("/api/comments", commentRoutes);
app.use("/api/reports", reportRoutes);
// Blog routes (preferred) + backward-compatible diseases alias
app.use("/api/blogs", blogRoutes);
app.use("/api/diseases", blogRoutes);
app.use("/api/clinics", clinicRoutes);
app.use("/api/appointments", appointmentRoutes);
startFineTuneScheduler();

// 🔹 Start Server
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
    console.log(`🚀 Server running on port ${PORT}`);
});
