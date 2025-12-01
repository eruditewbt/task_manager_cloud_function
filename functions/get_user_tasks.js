/**
 * routes/get_user_tasks.js
 * Refactored for robustness and maintainability
 */

const admin = require("firebase-admin");

// eslint-disable-next-line valid-jsdoc
/**
 * GET /get-user-tasks
 * Query params: ?user_id=...&user_key=...
 */
async function getUserTasks(req, res) {
  if (req.method.toUpperCase() !== "GET") {
    return res.status(405).json({error: "Method not allowed"});
  }

  try {
    const {user_id: userId, user_key: userKey} = req.query;

    if (!userId || !userKey) {
      return res
          .status(400)
          .json({error: "User ID and user key are required"});
    }

    const firestore = admin.firestore();
    const userRef = firestore.collection("users").doc(userId);
    const userDoc = await userRef.get();

    if (!userDoc.exists) {
      return res.status(404).json({error: "User not found"});
    }

    const userData = userDoc.data() || {};

    if (userData.userKey !== userKey) {
      return res.status(403).json({error: "Invalid user key"});
    }

    const taskIds = Array.isArray(userData.taskIds) ? userData.taskIds : [];

    if (taskIds.length === 0) {
      return res.status(200).json({tasks: []});
    }

    const tasksRef = firestore.collection("tasks");

    // Fetch tasks in parallel for efficiency
    const taskPromises = taskIds.map(async (taskId) => {
      const taskDoc = await tasksRef.doc(taskId).get();
      return taskDoc.exists ? {id: taskId, ...taskDoc.data()} : null;
    });

    const tasks = (await Promise.all(taskPromises)).filter(Boolean);

    return res.status(200).json({tasks});
  } catch (err) {
    console.error("getUserTasks error:", err);
    return res.status(500).json({error: "Internal server error"});
  }
}

module.exports = {getUserTasks};
