// Get user task. Dart

// ## Get User Tasks 

import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_admin/firebase_admin.dart';
import 'package:shelf/shelf.dart';
import 'dart:convert';
Future<Response> getUserTasks(
  app,
  Request req,
  Map<String, dynamic> secrets,
) async {
  try {
    final params = req.url.queryParameters;
    final userId = params['user_id'];
    final userKey = params['user_key'];

    if (userId == null || userKey == null) {
      return Response(
        400,
        body: jsonEncode({'error': 'User ID and user key are required'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final firestore = FirebaseFirestore.instanceFor(app: app);
    final userRef = firestore.collection('users').doc(userId);
    final userDoc = await userRef.get();

    if (!userDoc.exists) {
      return Response(
        404,
        body: jsonEncode({'error': 'User not found'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final userData = userDoc.data() ?? {};

    if (userData['userKey'] != userKey) {
      return Response(
        403,
        body: jsonEncode({'error': 'Invalid user key'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final taskIds = List<String>.from(userData['taskIds'] ?? []);

    if (taskIds.isEmpty) {
      return Response.ok(
        jsonEncode({'tasks': []}),
        headers: {'content-type': 'application/json'},
      );
    }

    final tasksRef = firestore.collection('tasks');
    final tasks = <Map<String, dynamic>>[];

    for (final taskId in taskIds) {
      final doc = await tasksRef.doc(taskId).get();

      if (doc.exists) {
        tasks.add(doc.data() as Map<String, dynamic>);
      }
    }

    return Response.ok(
      jsonEncode({'tasks': tasks}),
      headers: {'content-type': 'application/json'},
    );
  } catch (e, st) {
    print('getUserTasks error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}