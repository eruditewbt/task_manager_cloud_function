/**
 * routes/get_user.js
 * Refactored for robustness and maintainability
 */

const admin = require("firebase-admin");

// eslint-disable-next-line valid-jsdoc
/**
 * GET /get-user
 * Query params: ?user_id=...&user_key=...
 */
async function getUser(req, res, secrets = {}) {
  if (req.method.toUpperCase() !== "GET") {
    return res.status(405).json({error: "Method not allowed"});
  }

  try {
    const {user_id: userId, user_key: userKey} = req.query;

    if (!userId) {
      return res.status(400).json({error: "User ID is required"});
    }

    const firestore = admin.firestore();
    const userRef = firestore.collection("users").doc(userId);
    const userDoc = await userRef.get();

    if (!userDoc.exists) {
      return res.status(404).json({error: "User not found"});
    }

    const userData = userDoc.data() || {};

    // Return limited info if userKey missing or invalid
    if (!userKey || userKey !== secrets.userKey) {
      return res.status(200).json({
        id: userId,
        name: userData.name,
        email: userData.email,
      });
    }

    // Return full user data
    return res.status(200).json({id: userId, ...userData});
  } catch (err) {
    console.error("getUser error:", err);
    return res.status(500).json({error: "Internal server error"});
  }
}

module.exports = {getUser};
