const axios = require("axios");
const Feedback = require("../models/Feedback");
const FineTuneLog = require("../models/FineTuneLog");

const AI_FINE_TUNE_URL = process.env.AI_FINE_TUNE_URL || "http://localhost:8002/ai/fine-tune";
const AI_FINE_TUNE_TIMEOUT_MS = parseInt(process.env.AI_FINE_TUNE_TIMEOUT_MS || "600000", 10);

const getLastSuccessAt = async () => {
    const last = await FineTuneLog.findOne({ status: "success" }).sort({ createdAt: -1 }).lean();
    return last ? last.createdAt : null;
};

const countNewFeedback = async (afterDate) => {
    const filter = { isCorrect: false };
    if (afterDate) {
        filter.createdAt = { $gt: afterDate };
    }
    return Feedback.countDocuments(filter);
};

const triggerFineTune = async ({ triggeredBy = "scheduler" } = {}) => {
    const lastSuccessAt = await getLastSuccessAt();
    const newDataCount = await countNewFeedback(lastSuccessAt);

    if (newDataCount <= 0) {
        await FineTuneLog.create({
            status: "skipped",
            triggeredBy,
            reason: "no_new_data",
            newDataCount
        });
        return { status: "skipped", reason: "no_new_data" };
    }

    try {
        const response = await axios.post(AI_FINE_TUNE_URL, {}, { timeout: AI_FINE_TUNE_TIMEOUT_MS });
        const weightsPath =
            response?.data?.weights_path ||
            response?.data?.weightsPath ||
            response?.data?.weights_saved ||
            null;

        await FineTuneLog.create({
            status: "success",
            triggeredBy,
            newDataCount,
            weightsPath,
            response: response?.data || null
        });

        return { status: "success", weightsPath, response: response?.data || null };
    } catch (error) {
        const errorData = error?.response?.data || error?.message || "Fine-tune request failed";
        const errorText = typeof errorData === "string" ? errorData : JSON.stringify(errorData);

        await FineTuneLog.create({
            status: "failed",
            triggeredBy,
            reason: "fine_tune_failed",
            newDataCount,
            error: errorText
        });

        return { status: "failed", error: errorData };
    }
};

module.exports = { triggerFineTune };
