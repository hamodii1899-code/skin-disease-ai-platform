const axios = require("axios");
const fs = require("fs");
const FormData = require("form-data");

const BLOOD_DETECT_URL = process.env.BLOOD_DETECT_URL || "http://localhost:8004/predict";

const detectBloodInImage = async (imagePath) => {
    try {
        const form = new FormData();
        form.append("image", fs.createReadStream(imagePath));

        const response = await axios.post(BLOOD_DETECT_URL, form, {
            headers: form.getHeaders(),
        });

        const result = response?.data?.result;
        if (typeof result === "string") {
            return result.toLowerCase() === "blood";
        }

        return false;
    } catch (error) {
        return false;
    }
};

module.exports = { detectBloodInImage };
