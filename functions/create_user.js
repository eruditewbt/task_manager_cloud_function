/**
 * routes/create_user.js
 * Refactored for robustness and maintainability
 */

const admin = require("firebase-admin");

// eslint-disable-next-line valid-jsdoc
/**
 * Validate user input
 */
function validateUserInput(body) {
  const errors = [];

  if (!body.name || typeof body.name !== "string") {
    errors.push("Invalid or missing 'name'");
  }

  if (!body.email || typeof body.email !== "string") {
    errors.push("Invalid or missing 'email'");
  }

  if (!body.userKey || typeof body.userKey !== "string") {
    errors.push("Invalid or missing 'userKey'");
  }

  if (body.userId && typeof body.userId !== "string") {
    errors.push("'userId' must be a string if provided");
  }

  return errors;
}

// eslint-disable-next-line valid-jsdoc
/**
 * Normalize user object with defaults
 */
function normalizeUser(body, userId, ip, userAgent) {
  return {
    name: body.name,
    email: body.email,
    userKey: body.userKey,
    taskIds: [],
    ip,
    userAgent,
    createdAt: new Date().toISOString(),
    userId,
  };
}

// eslint-disable-next-line valid-jsdoc
/**
 * POST /create-user
 */
async function createUser(req, res) {
  if (req.method.toUpperCase() !== "POST") {
    return res.status(405).json({error: "Method not allowed"});
  }

  try {
    const body = req.body;

    // Validate input
    const validationErrors = validateUserInput(body);
    if (validationErrors.length > 0) {
      return res.status(400).json({errors: validationErrors});
    }

    const firestore = admin.firestore();
    const userId = body.userId || firestore.collection("users").doc().id;

    const ip =
      req.ip ||
      req.headers["x-forwarded-for"] ||
      (req.connection && req.connection.remoteAddress) ||
      null;
    const userAgent = req.headers["user-agent"] || null;

    const userRef = firestore.collection("users").doc(userId);
    const userDoc = await userRef.get();

    if (userDoc.exists) {
      return res.status(409).json({error: "User already exists"});
    }

    const userData = normalizeUser(body, userId, ip, userAgent);

    await userRef.set(userData);

    return res.status(201).json({userId, user: userData});
  } catch (err) {
    console.error("createUser error:", err);
    return res.status(500).json({error: "Internal server error"});
  }
}

module.exports = {createUser};
