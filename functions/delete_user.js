/**
 * routes/delete_user.js
 * Refactored from Dart delete_user.dart
 */

// const admin = require("firebase-admin");

// eslint-disable-next-line valid-jsdoc
/**
 * DELETE /delete-user
 * Query params: ?user_id=...
 */
async function deleteUser(admin, req, secrets, res) {
  try {
    if (req.method.toUpperCase() !== "DELETE") {
      return res.status(405).json({error: "Method not allowed"});
    }

    const userId = req.query.user_id;

    if (!userId || secrets.id !== userId) {
      return res.status(400).json({error: "Invalid request"});
    }

    const firestore = admin.firestore();
    const userRef = firestore.collection("users").doc(userId);
    const userDoc = await userRef.get();

    if (!userDoc.exists) {
      return res.status(404).json({error: "User not found"});
    }

    // Delete user
    await userRef.delete();

    // Remove userId from all tasks that contain it
    try {
      const tasksRef = firestore.collection("tasks");
      const snapshot = await tasksRef
          .where("userIds", "array-contains", userId)
          .get();

      await Promise.all(
          snapshot.docs.map((doc) =>
            doc.ref.update({
              userIds: admin.firestore.FieldValue.arrayRemove(userId),
            }),
          ),
      );
    } catch (err) {
      console.warn("Failed to remove user from tasks:", err);
    }

    return res.json({message: "User deleted successfully"});
  } catch (err) {
    console.error("deleteUser error:", err);
    return res
        .status(500)
        .json({error: err.message || "internal server error"});
  }
}

module.exports = {deleteUser};
