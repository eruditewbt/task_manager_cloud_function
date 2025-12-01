/**
 * routes/log_request.js
 * Refactored logAction helper
 */

const admin = require("firebase-admin");

/**
 * Logs an action on a given task document in Firestore.
 *
 * @param {string} taskId - Firestore document ID for the task
 * @param {string} userId - ID of the user performing the action
 * @param {string} action - Action name (e.g. "update-task")
 * @return {Promise<object>} - Returns a map like { [taskId]: [userActions] }
 */
async function logAction(taskId, userId, action) {
  if (!taskId || !userId || !action) {
    console.warn("logAction skipped: missing parameters");
    return {};
  }

  try {
    const firestore = admin.firestore();
    const taskRef = firestore.collection("tasks").doc(taskId);
    const taskSnap = await taskRef.get();

    if (!taskSnap.exists) {
      console.warn(`logAction skipped: task ${taskId} not found`);
      return {};
    }

    const taskData = taskSnap.data() || {};
    const actionLog = taskData.actionLog || {};
    const timestamp = new Date().toISOString();
    const userAction = {action, timestamp};

    // Initialize the array for this user if missing
    if (!Array.isArray(actionLog[userId])) {
      actionLog[userId] = [];
    }

    // Add new entry
    actionLog[userId].push(userAction);

    // Persist back with merge
    await taskRef.set({actionLog}, {merge: true});

    return {[taskId]: actionLog[userId]};
  } catch (err) {
    console.error("logAction error:", err);
    return {};
  }
}

module.exports = {logAction};
