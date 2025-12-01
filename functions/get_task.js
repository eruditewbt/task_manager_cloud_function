/* eslint-disable linebreak-style */
/**
 * routes/get_task.js
 * Refactored for robustness and maintainability
 */

const admin = require("firebase-admin");
const {logAction} = require("./log_request"); // Ensure this is your JS version

// eslint-disable-next-line valid-jsdoc
/**
 * GET /get-task
 * Query params: ?task_id=...
 */
async function getTask(req, res, secrets) {
  if (req.method.toUpperCase() !== "GET") {
    return res.status(405).json({error: "Method not allowed"});
  }

  try {
    const taskId = req.query.task_id;

    if (!taskId || typeof taskId !== "string") {
      return res.status(400).json({error: "Valid Task ID is required"});
    }

    // Optional: log the action
    let actionLog = null;
    if (secrets.id!=null) {
      try {
        actionLog = await logAction(req.app, taskId, secrets.id, "get-task");
      } catch (logErr) {
        console.warn("Failed to log action:", logErr);
      }
    }

    const firestore = admin.firestore();
    const taskRef = firestore.collection("tasks").doc(taskId);
    const taskDoc = await taskRef.get();

    if (!taskDoc.exists) {
      return res.status(404).json({error: "Task not found"});
    }

    const taskData = {id: taskId, ...taskDoc.data()};

    return res.status(200).json({task: taskData, actionLog});
  } catch (err) {
    console.error("getTask error:", err);
    return res.status(500).json({error: "Internal server error"});
  }
}

module.exports = {getTask};
