/**
 * routes/delete_task.js
 * Refactored from Dart delete_task.dart
 */

// const admin = require("firebase-admin");
const {logAction} = require("./log_request");

// eslint-disable-next-line valid-jsdoc
/**
 * DELETE /delete-task
 * Query params: ?task_id=...
 */
async function deleteTask(admin, req, secrets, res) {
  try {
    if (req.method.toUpperCase() !== "DELETE") {
      return res.status(405).json({error: "Method not allowed"});
    }

    const taskId = req.query.task_id;
    const userId = secrets.id;

    if (!taskId) {
      return res.status(400).json({error: "Task ID is required"});
    }

    const firestore = admin.firestore();
    const taskRef = firestore.collection("tasks").doc(taskId);
    const taskDoc = await taskRef.get();

    if (!taskDoc.exists) {
      return res.status(404).json({error: "Task not found"});
    }

    const taskData = taskDoc.data() || {};

    if (taskData.creator !== userId) {
      return res.status(403).json({error: "Unauthorized"});
    }

    // Delete the task
    await taskRef.delete();

    // Clean up task references from users
    const userIds = Array.isArray(taskData.userIds) ? taskData.userIds : [];
    await Promise.all(
        userIds.map(async (uid) => {
          try {
            const userRef = firestore.collection("users").doc(uid);
            const userSnap = await userRef.get();
            if (!userSnap.exists) return;

            const userData = userSnap.data() || {};
            // eslint-disable-next-line max-len
            const taskIds = Array.isArray(userData.taskIds) ? userData.taskIds : [];
            const updatedTaskIds = taskIds.filter((id) => id !== taskId);

            await userRef.update({taskIds: updatedTaskIds});
          } catch (err) {
            console.warn(`Failed cleaning up taskIds for user ${uid}:`, err);
          }
        }),
    );

    // Log the delete action
    const actionLog = await logAction(admin, taskId, userId, "delete-task");

    return res.json({
      message: "Task deleted successfully",
      actionLog,
    });
  } catch (err) {
    console.error("deleteTask error:", err);
    // eslint-disable-next-line max-len
    return res.status(500).json({error: err.message || "internal server error"});
  }
}

module.exports = {deleteTask};
