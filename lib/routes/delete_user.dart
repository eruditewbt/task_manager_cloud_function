// Delete user

// lib/routes/delete_user.

import 'dart:convert';
// import 'package:firebase_admin/firebase_admin.dart';
import 'package:shelf/shelf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


Future<Response> deleteUser(
  app,
  Request req,
  Map<String, dynamic> secrets,
) async {
  try {
    final params = req.url.queryParameters;
    final userId = params['user_id'];

    if (userId == null || secrets['id'] != userId) {
      return Response(
        400,
        body: jsonEncode({'error': 'Invalid request'}),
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

    final callerId = secrets['id'];
    if (callerId != userId) {
      return Response(
        403,
        body: jsonEncode({'error': 'Unauthorized'}),
        headers: {'content-type': 'application/json'},
      );
    }

    await userRef.delete();

    try {
      final tasksRef = firestore.collection('tasks');
      final querySnapshot = await tasksRef.where('userIds', arrayContains: userId).get();
      for (final doc in querySnapshot.docs) {
        await doc.reference.update({
          'userIds': FieldValue.arrayRemove([userId]),
        });
      }
    } catch (_) {}

    return Response.ok(
      jsonEncode({'message': 'User deleted successfully'}),
      headers: {'content-type': 'application/json'},
    );
  } catch (e, st) {
    print('deleteUser error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}