const { triggerFineTune } = require("./fineTuneTrigger.service");

const WEEK_MS = 7 * 24 * 60 * 60 * 1000;
let schedulerStarted = false;

const startFineTuneScheduler = () => {
    if (schedulerStarted) {
        return;
    }
    schedulerStarted = true;

    const enabledValue = String(process.env.ENABLE_FINE_TUNE_SCHEDULER || "true").toLowerCase();
    if (enabledValue === "false" || enabledValue === "0") {
        return;
    }

    const run = async () => {
        try {
            await triggerFineTune({ triggeredBy: "scheduler" });
        } catch (err) {
            return;
        }
    };

    setInterval(run, WEEK_MS);
};

module.exports = { startFineTuneScheduler };
