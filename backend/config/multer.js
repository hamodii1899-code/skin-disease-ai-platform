const multer = require("multer");
const path = require("path");
const fs = require("fs");

// 🔹 Ensure directories exist
const postDir = "uploads/posts";
const diseaseDir = "uploads/diseases";

if (!fs.existsSync(postDir)) {
    fs.mkdirSync(postDir, { recursive: true });
}
if (!fs.existsSync(diseaseDir)) {
    fs.mkdirSync(diseaseDir, { recursive: true });
}

// 🔹 Storage for post images
const postStorage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, postDir);
    },
    filename: (req, file, cb) => {
        cb(null, Date.now() + path.extname(file.originalname));
    }
});
const uploadPostImage = multer({ storage: postStorage });

// 🔹 Storage for disease images
const diseaseStorage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, diseaseDir);
    },
    filename: (req, file, cb) => {
        cb(null, Date.now() + path.extname(file.originalname));
    }
});
const uploadDiseaseImage = multer({ storage: diseaseStorage });

// ✅ Export both
module.exports = {
    uploadPostImage,
    uploadDiseaseImage
};
