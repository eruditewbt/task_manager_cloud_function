/**
 * routes/update.js
 * Refactored from Dart `update` function
 */

const admin = require("firebase-admin");
const {logAction} = require("./log_request");

/**
 * PATCH /update
 * Updates a user or task in Firestore
 *
 * @param {object} req - Express request
 * @param {object} secrets - validated secrets object
 * @param {object} res - Express response
 */
exports.update = async (req, secrets, res) => {
  try {
    if (req.method.toUpperCase() !== "PATCH") {
      return res.status(405).json({error: "Method not allowed"});
    }

    const {type, id} = req.query;
    if (!type || !id) {
      return res.status(400).json({error: "Type and ID are required"});
    }

    const firestore = admin.firestore();
    const body = req.body;

    // --- USER UPDATE ---
    if (type === "user") {
      if (secrets.id !== id) {
        return res.status(403).json({error: "Unauthorized"});
      }

      const userRef = firestore.collection("users").doc(id);
      const userSnap = await userRef.get();

      if (!userSnap.exists) {
        return res.status(404).json({error: "User not found"});
      }

      await userRef.update(body);
      return res.json({message: "User updated successfully"});
    } else if (type === "task") {
      if (!Array.isArray(secrets.tasks) || !secrets.tasks.includes(id)) {
        return res.status(403).json({error: "Unauthorized"});
      }

      const taskRef = firestore.collection("tasks").doc(id);
      const taskSnap = await taskRef.get();
      if (!taskSnap.exists) {
        return res.status(404).json({error: "Task not found"});
      }

      const taskData = taskSnap.data() || {};
      const oldSharedUsers = taskData.sharedUser || [];
      const newSharedUsers = Array.isArray(body.sharedUser) ?
        body.sharedUser :
        [];

      // Handle additions
      for (const u of newSharedUsers) {
        if (!oldSharedUsers.find((x) => x.id === u.id)) {
          const userRef = firestore.collection("users").doc(u.id);
          const userSnap = await userRef.get();
          const userData = userSnap.exists ? userSnap.data() : {};
          const taskIds = Array.isArray(userData.taskIds) ?
            userData.taskIds :
            [];
          if (!taskIds.includes(id)) taskIds.push(id);
          await userRef.set({...userData, taskIds}, {merge: true});
        }
      }

      // Handle removals
      const removedUsers = oldSharedUsers.filter(
          (u) => !newSharedUsers.find((x) => x.id === u.id),
      );
      for (const u of removedUsers) {
        const userRef = firestore.collection("users").doc(u.id);
        const userSnap = await userRef.get();
        const userData = userSnap.exists ? userSnap.data() : {};
        const taskIds = (userData.taskIds || []).filter((t) => t !== id);
        await userRef.set({...userData, taskIds}, {merge: true});
      }

      // Update task
      await taskRef.update(body);

      // Log action
      const actionLog = await logAction(id, secrets.id, "update-task");

      return res.json({
        message: "Task updated successfully",
        actionLog,
      });
    } else {
      return res.status(400).json({error: "Invalid type"});
    }
  } catch (e) {
    console.error("update error:", e);
    return res
        .status(500)
        .json({error: e.message || "internal server error"});
  }
};
