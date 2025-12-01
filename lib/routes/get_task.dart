// Get task. Dart

// ## Additional Routes
// lib/routes/get_task.dart
import 'dart:convert';
import 'package:shelf/shelf.dart';
// import 'package:firebase_admin/firebase_admin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'log_request.dart';

Future<Response> getTask(
  app,
  Request req,
  Map<String, dynamic> secrets,
) async {
  try {
    final params = req.url.queryParameters;
    final taskId = params['task_id'];

    if (taskId == null) {
      return Response(
        400,
        body: jsonEncode({'error': 'Task ID is required'}),
        headers: {'content-type': 'application/json'},
      );
    }
    final actionLog =
        await logAction(app, taskId, secrets['id'], 'delete-task');

    final firestore = FirebaseFirestore.instanceFor(app: app);
    final taskRef = firestore.collection('tasks').doc(taskId);
    final taskDoc = await taskRef.get();

    if (!taskDoc.exists) {
      return Response(
        404,
        body: jsonEncode({'error': 'Task not found'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final taskData = taskDoc.data() ?? {};
    taskData['id'] = taskId;
    // final actionLog = await logAction(app, taskId, secrets['id'], 'get-task');
    return Response.ok(
      jsonEncode({'task': taskData, 'actionLog': actionLog}),
      headers: {'content-type': 'application/json'},
    );
  } catch (e, st) {
    print('getTask error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}
