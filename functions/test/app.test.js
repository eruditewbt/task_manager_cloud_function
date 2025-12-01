// /**
//  * app.test.js
//  * Test file for Task Manager Firebase backend
//  */

// const request = require("supertest");
// const express = require("express");
// const bodyParser = require("body-parser");
// const admin = require("firebase-admin");

// // Import route handlers
// const {createUser} = require("../routes/create_user");
// const {getUser} = require("../routes/get_user");
// const {getUserTasks} = require("../routes/get_user_tasks");
// const {createTask} = require("../routes/create_task");
// const {getTask} = require("../routes/get_task");
// const {deleteTask} = require("../routes/delete_task");
// const {deleteUser} = require("../routes/delete_user");

// // Initialize Firebase Admin (mock or real)
// if (!admin.apps.length) {
//   admin.initializeApp({
//     credential: admin.credential.applicationDefault(),
//   });
// }

// const appInstance = admin.app();
// // const firestore = admin.firestore();

// // Setup Express app
// const app = express();
// app.use(bodyParser.json());

// // Mock secrets for tests
// const secrets = {id: "test-user-id", userKey: "secret123"};

// // Define routes for testing
// app.post("/create-user", (req, res) =>
//   createUser(appInstance, req, secrets, res),
// );
// app.get("/get-user", (req, res) => getUser(appInstance, req, secrets, res));
// app.get("/get-user-tasks", (req, res) =>
//   getUserTasks(appInstance, req, secrets, res),
// );
// app.post("/create-task", (req, res) =>
//   createTask(appInstance, req, secrets, res),
// );
// app.get("/get-task", (req, res) => getTask(appInstance, req, secrets, res));
// app.delete("/delete-task", (req, res) =>
//   deleteTask(appInstance, req, secrets, res),
// );
// app.delete("/delete-user", (req, res) =>
//   deleteUser(appInstance, req, secrets, res),
// );

// describe("Task Manager API", () => {
//   let userId;
//   let taskId;

//   // Test creating a user
//   it("should create a user", async () => {
//     const response = await request(app).post("/create-user").send({
//       name: "Test User",
//       email: "test@example.com",
//       userKey: "secret123",
//     });

//     expect(response.status).toBe(200);
//     expect(response.body.userId).toBeDefined();
//     userId = response.body.userId;
//   });

//   // Test getting user info
//   it("should get user data", async () => {
//     const response = await request(app)
//         .get("/get-user")
//         .query({user_id: userId, user_key: "secret123"});

//     expect(response.status).toBe(200);
//     expect(response.body.email).toBe("test@example.com");
//   });

//   // Test creating a task
//   it("should create a task", async () => {
//     const response = await request(app)
//         .post("/create-task")
//         .send({
//           title: "Test Task",
//           description: "Task description",
//           creator: userId,
//           sharedUser: [{id: userId}],
//         });

//     expect(response.status).toBe(200);
//     expect(response.body.taskId).toBeDefined();
//     taskId = response.body.taskId;
//   });

//   // Test getting the task
//   it("should get the task", async () => {
//     const response = await request(app)
//         .get("/get-task")
//         .query({task_id: taskId});

//     expect(response.status).toBe(200);
//     expect(response.body.task.title).toBe("Test Task");
//   });

//   // Test getting user tasks
//   it("should get user tasks", async () => {
//     const response = await request(app)
//         .get("/get-user-tasks")
//         .query({user_id: userId, user_key: "secret123"});

//     expect(response.status).toBe(200);
//     expect(response.body.tasks.length).toBeGreaterThanOrEqual(1);
//   });

//   // Test deleting a task
//   it("should delete the task", async () => {
//     const response = await request(app)
//         .delete("/delete-task")
//         .query({task_id: taskId});

//     expect(response.status).toBe(200);
//     expect(response.body.message).toBe("Task deleted successfully");
//   });

//   // Test deleting the user
//   it("should delete the user", async () => {
//     const response = await request(app)
//         .delete("/delete-user")
//         .query({user_id: userId});

//     expect(response.status).toBe(200);
//     expect(response.body.message).toBe("User deleted successfully");
//   });
// });
