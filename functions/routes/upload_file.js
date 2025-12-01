/**
 * routes/uploadFile.js
 * Refactored from Dart Upload.dart
 */

const {Buffer} = require("buffer");

/**
 * Uploads a Base64-encoded file to Firebase Storage
 *
 * @param {admin.app.App} admin - Firebase Admin instance
 * @param {object} req - Express request
 * @param {object} secrets - validated secrets object
 * @param {object} res - Express response
 */
exports.uploadFile = async (admin, req, secrets, res) => {
  try {
    // Only POST allowed
    if (req.method.toUpperCase() !== "POST") {
      return res.status(405).json({error: "Method not allowed"});
    }

    const {fileBase64, fileName} = req.body;

    if (!fileBase64 || typeof fileBase64 !== "string") {
      return res.status(400).json({error: "fileBase64 must be provided"});
    }

    const name =
      fileName && typeof fileName === "string" ?
        fileName :
        `upload_${Date.now()}`;

    const buffer = Buffer.from(fileBase64, "base64");

    const bucket = admin.storage().bucket();
    const file = bucket.file(`uploads/${name}`);

    await file.save(buffer, {
      resumable: false,
      metadata: {
        contentType: "application/octet-stream",
      },
    });

    const [signedUrl] = await file.getSignedUrl({
      action: "read",
      expires: Date.now() + 1000 * 60 * 60 * 24 * 7, // 7 days
    });

    return res.json({
      name,
      uri: signedUrl,
    });
  } catch (err) {
    console.error("uploadFile error:", err);
    return res
        .status(500)
        .json({error: err.message || "internal server error"});
  }
};
