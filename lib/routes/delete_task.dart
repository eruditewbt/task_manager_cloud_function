// import 'dart:io';
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'log_request.dart';

Future<Response> deleteTask(
  app,
  Request req,
  Map<String, dynamic> secrets,
) async {
  try {
    final params = req.url.queryParameters;
    final taskId = params['task_id'];
    final userId = secrets['id'];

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

    if (taskData['creator'] != userId) {
      return Response(
        403,
        body: jsonEncode({'error': 'Unauthorized'}),
        headers: {'content-type': 'application/json'},
      );
    }

    await taskRef.delete();

    final userIds = List<String>.from(taskData['userIds'] ?? []);

    for (final u in userIds) {
      final userRef = firestore.collection('users').doc(u);
      final userDoc = await userRef.get();
      Map<String, dynamic> userData =
          userDoc.data() ?? {};
      userData['taskIds'] = [
        ...userData['taskIds'] ?? []
          ..remove(taskId)
      ];
      try {
        await userRef.update(userData);
      } catch (_) {}
    }

    return Response.ok(
      jsonEncode(
          {'message': 'Task deleted successfully', 'actionLog': actionLog}),
      headers: {'content-type': 'application/json'},
    );
  } catch (e, st) {
    print('deleteTask error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}
