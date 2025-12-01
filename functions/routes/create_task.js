/**
 * routes/create_task.js
 * Refactored for robustness and maintainability
 */

const admin = require("firebase-admin");

// eslint-disable-next-line valid-jsdoc
/**
 * Validate and normalize task input
 */
function validateTaskInput(body) {
  const errors = [];
  if (!body.title || typeof body.title !== "string") {
    errors.push("Invalid or missing 'title'");
  }
  if (!body.description || typeof body.description !== "string") {
    errors.push("Invalid or missing 'description'");
  }

  if (body.sharedUser && !Array.isArray(body.sharedUser)) {
    errors.push("'sharedUser' must be an array");
  } else if (Array.isArray(body.sharedUser)) {
    body.sharedUser.forEach((u, i) => {
      if (!u.id || typeof u.id !== "string") {
        errors.push(`sharedUser[${i}] must have a valid 'id'`);
      }
    });
  }

  // Optional: Validate dates
  ["startDate", "endDate"].forEach((dateField) => {
    if (body[dateField] && isNaN(Date.parse(body[dateField]))) {
      errors.push(`Invalid date format for '${dateField}'`);
    }
  });

  return errors;
}

// eslint-disable-next-line valid-jsdoc
/**
 * Normalize task object with defaults
 */
function normalizeTask(body, taskId) {
  return {
    creator: body.creator || null,
    title: body.title,
    type: body.type || null,
    shared: body.shared || false,
    startDate: body.startDate || null,
    endDate: body.endDate || null,
    duration: body.duration || null,
    priority: body.priority || null,
    description: body.description,
    location: body.location || null,
    links: Array.isArray(body.links) ? body.links : [],
    attachments: Array.isArray(body.attachments) ? body.attachments : [],
    status: body.status || "to do",
    subtitle: body.subtitle || null,
    time: body.time || null,
    isRecurring: body.isRecurring || false,
    recurrenceRule: body.recurrenceRule || null,
    comments: Array.isArray(body.comments) ? body.comments : [],
    sharedUser: Array.isArray(body.sharedUser) ? body.sharedUser : [],
    timeSpent: typeof body.timeSpent === "number" ? body.timeSpent : 0,
    createdAt: new Date().toISOString(),
    taskId,
  };
}

// eslint-disable-next-line valid-jsdoc
/**
 * POST /create-task
 */
async function createTask(req, res) {
  if (req.method.toUpperCase() !== "POST") {
    return res.status(405).json({error: "Method not allowed"});
  }

  try {
    const body = req.body;

    // Validate input
    const validationErrors = validateTaskInput(body);
    if (validationErrors.length > 0) {
      return res.status(400).json({errors: validationErrors});
    }

    const firestore = admin.firestore();
    const taskId = body.id || firestore.collection("tasks").doc().id;
    const taskRef = firestore.collection("tasks").doc(taskId);

    const taskData = normalizeTask(body, taskId);

    // Save task
    await taskRef.set(taskData);

    // Update shared users in batch
    if (Array.isArray(taskData.sharedUser) && taskData.sharedUser.length > 0) {
      const batch = firestore.batch();
      taskData.sharedUser.forEach((user) => {
        const userRef = firestore.collection("users").doc(user.id);
        batch.set(
            userRef,
            {taskIds: admin.firestore.FieldValue.arrayUnion(taskId)},
            {merge: true},
        );
      });
      await batch.commit();
    }

    return res.status(201).json({taskId, task: taskData});
  } catch (err) {
    console.error("createTask error:", err);
    return res.status(500).json({error: "Internal server error"});
  }
}

module.exports = {createTask};
