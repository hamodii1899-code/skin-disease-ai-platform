const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

const DEFAULT_DATASET_ROOT = path.resolve(process.cwd(), "balanced_dataset");
const SHARED_DATASET_ROOT = path.resolve(process.cwd(), "..", "AiServices", "HumanInTheLoopApi", "balanced_dataset");
const DATASET_ROOT = process.env.DATASET_ROOT
    ? path.resolve(process.env.DATASET_ROOT)
    : (fs.existsSync(DEFAULT_DATASET_ROOT) ? DEFAULT_DATASET_ROOT : SHARED_DATASET_ROOT);
const TRAIN_DIR = path.join(DATASET_ROOT, "train");

const generateId = () => {
    if (typeof crypto.randomUUID === "function") {
        return crypto.randomUUID();
    }
    return crypto.randomBytes(16).toString("hex");
};

const ensureDatasetAvailable = async () => {
    try {
        await fs.promises.access(TRAIN_DIR, fs.constants.R_OK);
    } catch (err) {
        throw new Error("Dataset directory not found");
    }
};

const getAvailableDiseaseLabels = async () => {
    await ensureDatasetAvailable();
    const entries = await fs.promises.readdir(TRAIN_DIR, { withFileTypes: true });
    return entries.filter((entry) => entry.isDirectory()).map((entry) => entry.name);
};

const validateDiseaseLabel = async (label) => {
    if (typeof label !== "string" || !label.trim()) {
        throw new Error("Invalid disease label");
    }
    const trimmed = label.trim();
    const labels = await getAvailableDiseaseLabels();
    if (!labels.includes(trimmed)) {
        throw new Error("Invalid disease label");
    }
    return trimmed;
};

const copyImageToDataset = async (imagePath, diseaseLabel) => {
    const label = await validateDiseaseLabel(diseaseLabel);
    const src = path.resolve(imagePath);

    try {
        await fs.promises.access(src, fs.constants.R_OK);
    } catch (err) {
        throw new Error("Image file not found");
    }

    const targetDir = path.join(TRAIN_DIR, label);
    await fs.promises.access(targetDir, fs.constants.R_OK);

    const ext = path.extname(src);
    for (;;) {
        const filename = `${generateId()}${ext}`;
        const dest = path.join(targetDir, filename);
        try {
            await fs.promises.copyFile(src, dest, fs.constants.COPYFILE_EXCL);
            return dest;
        } catch (err) {
            if (err && err.code === "EEXIST") {
                continue;
            }
            throw err;
        }
    }
};

module.exports = {
    copyImageToDataset,
    getAvailableDiseaseLabels,
    validateDiseaseLabel
};
