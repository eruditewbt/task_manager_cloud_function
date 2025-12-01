// import 'dart:io';
import 'dart:convert';
import 'package:shelf/shelf.dart';
// import 'package:firebase_admin/firebase_admin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'log_request.dart';

Future<Response> update(
  app,
  Request req,
  Map<String, dynamic> secrets,
) async {
  try {
    if (req.method.toUpperCase() != 'PATCH') {
      return Response(
        405,
        body: jsonEncode({'error': 'Method not allowed'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final params = req.url.queryParameters;
    final type = params['type'];
    final id = params['id'];

    if (type == null || id == null || secrets['id'] != id) {
      return Response(
        400,
        body: jsonEncode({'error': 'Type and ID are required'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final firestore = FirebaseFirestore.instanceFor(app: app);
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;

    if (type == 'user') {
      if (secrets['id'] != id) {
        return Response(
          400,
          body: jsonEncode({'error': 'Unauthorized ID'}),
          headers: {'content-type': 'application/json'},
        );
      }

      final userRef = firestore.collection('users').doc(id);
      final userDoc = await userRef.get();

      if (!userDoc.exists) {
        return Response(
          404,
          body: jsonEncode({'error': 'User not found'}),
          headers: {'content-type': 'application/json'},
        );
      }

      await userRef.update(body);
      return Response.ok(
        jsonEncode({'message': 'User updated successfully'}),
        headers: {'content-type': 'application/json'},
      );
    } else if (type == 'task') {
      if (!secrets['tasks'].contains(id)) {
        return Response(
          400,
          body: jsonEncode({'error': 'Unauthorized ID'}),
          headers: {'content-type': 'application/json'},
        );
      }

      final taskRef = firestore.collection('tasks').doc(id);
      final taskDoc = await taskRef.get();

      if (!taskDoc.exists) {
        return Response(
          404,
          body: jsonEncode({'error': 'Task not found'}),
          headers: {'content-type': 'application/json'},
        );
      }

      final dbusers = taskDoc.data()?['sharedUser'];
      final sharedUser = body['sharedUser'];

      for (final u in sharedUser) {
        if (dbusers.contains(u)) {
          dbusers.remove(u);
          continue;
        }
        final userRef = firestore.collection('users').doc(u['id']);
        Map<String, dynamic> userData = (await userRef.get()).data() ?? {};
        userData['taskIds'] = [...userData['taskIds'] ?? [], id];
        try {
          await userRef.update(userData);
        } catch (_) {}
      }

      if (dbusers.isNotEmpty) {
        for (final u in dbusers) {
          final userRef = firestore.collection('users').doc(u['id']);
          Map<String, dynamic> userData = (await userRef.get()).data() ?? {};
          userData['taskIds'] = [
            ...userData['taskIds'] ?? []
              ..remove(id)
          ];
          try {
            await userRef.update(userData);
          } catch (_) {}
        }
      }

      await taskRef.update(body);
      final actionLog = await logAction(app, id, secrets['id'], 'update-task');
      return Response.ok(
        jsonEncode(
            {'message': 'Task updated successfully', 'actionLog': actionLog}),
        headers: {'content-type': 'application/json'},
      );
    } else {
      return Response(
        400,
        body: jsonEncode({'error': 'Invalid type'}),
        headers: {'content-type': 'application/json'},
      );
    }
  } catch (e, st) {
    print('update error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}
