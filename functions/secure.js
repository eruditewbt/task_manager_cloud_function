/**
 * secure.js
 *
 * Equivalent of Dart's validateRequest function
 * Validates token, user-agent, and Firestore user data
 */

// const admin = require("firebase-admin");

/**
 * Validates incoming request headers and Firestore user data.
 *
 * @param {admin.app.App} app - The Firebase Admin app instance
 * @param {object} req - Express request
 * @param {string} route - Current route key (e.g. "create-user")
 * @return {Promise<object|null>} Returns a secrets object if valid, else null
 */
async function validateRequest(app, req, route) {
  try {
    const headers = req.headers;
    const userAgent = headers["user-agent"];
    const token = headers["token"];
    const userIdHeader = headers["user_id"];
    const userKeyHeader = headers["user_key"];

    // Secret key from environment
    const functions = require("firebase-functions");
    const secret = functions.config().myapp.secret_key;

    if (!secret || token !== secret || !userAgent) {
      return null;
    }

    // "create-user" route is special — skip user check
    if (route === "create-user") {
      return {};
    }

    if (!userIdHeader || !userKeyHeader) {
      return null;
    }

    // Initialize Firestore (using the provided app instance)
    const firestore = app.firestore();

    const docRef = firestore.collection("users").doc(userIdHeader);
    const docSnap = await docRef.get();

    if (!docSnap.exists) {
      return null;
    }

    const data = docSnap.data();
    if (!data) return null;

    // Validate stored info (IP check removed)
    if (data.userKey !== userKeyHeader || data.userAgent !== userAgent) {
      return null;
    }

    // Return combined data for downstream use
    return {...data, id: userIdHeader};
  } catch (e) {
    console.error("validateRequest error:", e);
    return null;
  }
}

module.exports = {validateRequest};
