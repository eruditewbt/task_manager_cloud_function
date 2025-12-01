// import 'dart:convert';

// import 'package:firebase_admin/firebase_admin.dart';
// import 'package:functions_framework/functions_framework.dart';
// import 'package:firebase_admin/src/app.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
// import 'routes/log_request.dart' show logAction;
import 'firebase_options.dart' show initFirebaseAdmin;
import 'routes/index.dart' as routes;
import 'secure.dart' show validateRequest;
// import 'package:cloud_firestore/cloud_firestore.dart';

// @CloudEvent()
Future<Response> handler(Request request) async {
  final app = await initFirebaseAdmin();

  final router = Router();

  router.get('/create-user', (Request request) async {
    final secrets = await validateRequest(app, request, 'create-user');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.createUser(app, request, secrets);
  });

  router.post('/create-task', (Request request) async {
    final secrets = await validateRequest(app, request, 'create-task');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.createTask(app, request, secrets);
  });

  router.get('/get-user-tasks', (Request request) async {
    final secrets = await validateRequest(app, request, 'get-user-tasks');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.getUserTasks(app, request, secrets);
  });

  router.get('/get-task', (Request request) async {
    final secrets = await validateRequest(app, request, 'get-task');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.getTask(app, request, secrets);
  });

  router.post('/update', (Request request) async {
    final secrets = await validateRequest(app, request, 'update');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.update(app, request, secrets);
  });

  router.post('/delete-user', (Request request) async {
    final secrets = await validateRequest(app, request, 'delete-user');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.deleteUser(app, request, secrets);
  });

  router.post('/delete-task', (Request request) async {
    final secrets = await validateRequest(app, request, 'delete-task');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.deleteTask(app, request, secrets);
  });

  router.post('/upload-file', (Request request) async {
    final secrets = await validateRequest(app, request, 'upload-file');
    if (secrets == null) {
      return Response.forbidden(
        '{"error":"Unauthorized"}',
        headers: {'content-type': 'application/json'},
      );
    }
    return await routes.uploadFile(app, request, secrets);
  });

  router.get('/get-user', (Request request) async {
    return await routes.getUser(app, request, {});
  });


  return router(request);
}
