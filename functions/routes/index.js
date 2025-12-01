/**
 * Firebase Functions entry point — Express-style
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const express = require("express");
const cors = require("cors");

// Route modules
const routes = require("./routes/index");
const {validateRequest} = require("./secure");
const {logAction} = require("./routes/log_request"); // optional logger

// Initialize Firebase Admin SDK
admin.initializeApp();

// Create Express app
const app = express();

// Middleware
app.use(cors({origin: true}));
app.use(express.json());
app.use(express.urlencoded({extended: true}));

// Optional logging middleware
app.use((req, res, next) => {
  logAction(req);
  next();
});

// Middleware factory: wraps validateRequest
/**
 * Middleware factory that validates requests using a secret key.
 * Wraps the `validateRequest` function to ensure the request:
 *   - has a JSON Content-Type header
 *   - is authorized using a route-specific secret
 *
 * @param {string} routeKey - The key used .
 * @return {function} Express middleware function `(req, res, next)` that
 *   validates the request and attaches the `secrets` object to `req`.
 *
 * @example
 * app.post('/protected-route', requireSecret('MY_ROUTE_KEY'), (req, res) => {
 *   res.json({ message: 'Success', secrets: req.secrets });
 * });
 */
function requireSecret(routeKey) {
  return async (req, res, next) => {
    try {
      if (
        !req.headers["content-type"] ||
        !req.headers["content-type"].includes("application/json")
      ) {
        return res.status(400).json({error: "Invalid Content-Type"});
      }

      const secrets = await validateRequest(admin, req, routeKey);
      if (!secrets) return res.status(403).json({error: "Unauthorized"});

      req.secrets = secrets;
      next();
    } catch (err) {
      console.error("validateRequest failed:", err);
      return res.status(500).json({error: "Internal server error"});
    }
  };
}


// Health check
app.get("/health", (req, res) => {
  res.status(200).json({
    status: "ok",
    timestamp: new Date().toISOString(),
    memoryUsage: process.memoryUsage(),
  });
});

// Route configuration
const routeConfig = [
  {
    path: "/create-user",
    method: "post",
    key: "create-user",
    handler: routes.createUser,
  },
  {
    path: "/create-task",
    method: "post",
    key: "create-task",
    handler: routes.createTask,
  },
  {
    path: "/get-user-tasks",
    method: "get",
    key: "get-user-tasks",
    handler: routes.getUserTasks,
  },
  {
    path: "/get-task",
    method: "get",
    key: "get-task",
    handler: routes.getTask,
  },
  {
    path: "/update",
    method: "patch",
    key: "update",
    handler: routes.update,
  },
  {
    path: "/delete-user",
    method: "delete",
    key: "delete-user",
    handler: routes.deleteUser,
  },
  {
    path: "/delete-task",
    method: "delete",
    key: "delete-task",
    handler: routes.deleteTask,
  },
  {
    path: "/upload-file",
    method: "post",
    key: "upload-file",
    handler: routes.uploadFile,
  },
  {
    path: "/get-user",
    method: "get", key: null, handler: routes.getUser,
  }, // no auth
];

// Register routes dynamically
routeConfig.forEach(({path, method, key, handler}) => {
  const middlewares = [];
  if (key) middlewares.push(requireSecret(key));

  app[method](path, ...middlewares, async (req, res) => {
    try {
      // Use req.secrets if available, else empty object
      const secrets = req.secrets || {};
      await handler(admin, req, secrets, res);
    } catch (err) {
      console.error(`${method.toUpperCase()} ${path} failed:`, err);
      res.status(500).json({
        error: "Internal server error",
      });
    }
  });
});

// Export Firebase function
exports.api = functions.https.onRequest(app);
