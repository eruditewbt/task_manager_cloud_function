import 'dart:convert';
import 'package:shelf/shelf.dart';
// import 'package:firebase_admin/firebase_admin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


Future<Response> getUser(
  app,
  Request req,
  Map<String, dynamic> secrets,
) async {
  try {
    final params = req.url.queryParameters;
    final userId = params['user_id'];
    final userKey = params['user_key'];

    if (userId == null) {
      return Response(
        400,
        body: jsonEncode({'error': 'User ID is required'}),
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

    final userData = userDoc.data() as Map<String, dynamic>;

    if (userKey == null || userKey != secrets['userKey']) {
      return Response.ok(
        jsonEncode({
          'name': userData['name'],
          'email': userData['email'],
        }),
        headers: {'content-type': 'application/json'},
      );
    } else {
      return Response.ok(
        jsonEncode(userData),
        headers: {'content-type': 'application/json'},
      );
    }
  } catch (e, st) {
    print('getUser error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}
