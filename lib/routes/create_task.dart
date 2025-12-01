// ## Create Task Route
// lib/routes/create_task.dart
// import 'dart:io';
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:firebase_admin/firebase_admin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<Response> createTask(
  app,
  Request req,
  Map<String, dynamic> secrets,
) async {
  try {
    if (req.method.toUpperCase() != 'POST') {
      return Response(
        405,
        body: jsonEncode({'error': 'Method not allowed'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final bodyString = await req.readAsString();
    final body = jsonDecode(bodyString) as Map<String, dynamic>;

    final title = body['title'] as String?;
    final description = body['description'] as String?;
    final List<dynamic> sharedUser = body['sharedUser'];

    if (title == null || description == null) {
      return Response(
        400,
        body: jsonEncode({'error': 'Required fields are missing'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final firestore = FirebaseFirestore.instanceFor(app: app);
    final id = body['id'] ?? firestore.collection('tasks').doc().id;
    final taskRef = firestore.collection('tasks').doc(id);

    await taskRef.set({
      'creator': body['creator'],
      'title': title,
      'type': body['type'],
      'shared': body['shared'],
      'startDate': body['startDate'],
      'endDate': body['endDate'],
      'duration': body['duration'],
      'priority': body['priority'],
      'description': description,
      'location': body['location'],
      'links': body['links'] ?? [],
      'attachments': body['attachments'] ?? [],
      'status': body['status'] ?? 'to do',
      'subtitle': body['subtitle'],
      'time': body['time'],
      'isRecurring': body['isRecurring'],
      'recurrenceRule': body['recurrenceRule'],
      'comments': body['comments'],
      'sharedUser': sharedUser,
      'timeSpent': body['timeSpent'] ?? 0,
      'createdAt': DateTime.now().toIso8601String(),
    });

    if (sharedUser.isNotEmpty) {
      for (final u in sharedUser) {
        final userRef = firestore.collection('users').doc(u['id']);
        final userDoc = await userRef.get();
        Map<String, dynamic> userData = userDoc.data() ?? {};
        userData['taskIds'] = [...userData['taskIds'] ?? [], id];
        try {
          await userRef.set(userData, SetOptions(merge: true));
        } catch (_) {}
      }
    }

    return Response.ok(
      jsonEncode({'taskId': id}),
      headers: {'content-type': 'application/json'},
    );
  } catch (e, st) {
    print('createTask error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}
