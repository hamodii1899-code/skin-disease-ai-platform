const axios = require("axios");

const TOXIC_COMMENT_SERVICE_URL =
    process.env.TOXIC_COMMENT_SERVICE_URL || "http://localhost:8003/predict";

const analyzeCommentToxicity = async (comment) => {
    try {
        const response = await axios.post(TOXIC_COMMENT_SERVICE_URL, { comment });
        const data = response?.data;

        if (!data || typeof data.labels !== "object" || data.labels === null) {
            const error = new Error("Invalid response from toxicity service");
            error.statusCode = 502;
            throw error;
        }

        return data;
    } catch (error) {
        if (error.statusCode) {
            throw error;
        }

        const statusCode = error.response?.status || 500;
        const message =
            error.response?.data?.message ||
            error.message ||
            "Failed to analyze comment";

        const wrappedError = new Error(message);
        wrappedError.statusCode = statusCode;
        throw wrappedError;
    }
};

module.exports = { analyzeCommentToxicity };
