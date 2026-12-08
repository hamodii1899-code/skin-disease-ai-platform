const isToxicComment = (labels = {}) => {
    if (!labels || typeof labels !== "object") {
        return false;
    }

    return Object.values(labels).some((value) => Number(value) === 1);
};

module.exports = isToxicComment;
