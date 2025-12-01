// Create user

// ## Create User Route (Realtime Database)
import 'dart:io';
import 'dart:convert';
import 'package:shelf/shelf.dart';
// import 'package:firebase_admin/firebase_admin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


Future<Response> createUser(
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

    final name = body['name'] as String?;
    final email = body['email'] as String?;
    final userId = body['userId'] as String?;
    final userKey = body['userKey'] as String?;
    final ip = req.context['shelf.io.connection_info'] is HttpConnectionInfo
        ? (req.context['shelf.io.connection_info'] as HttpConnectionInfo)
            .remoteAddress
            .address
        : req.headers['x-forwarded-for'];
    final userAgent = req.headers['user-agent'];

    if (name == null || email == null || userKey == null) {
      return Response(
        400,
        body: jsonEncode({'error': 'Name, Email, and User Key are required'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final firestore = FirebaseFirestore.instanceFor(app: app);

    if (userId != null && userId.isNotEmpty) {
      final userRef = firestore.collection('users').doc(userId);
      final userDoc = await userRef.get();

      if (userDoc.exists) {
        return Response(
          409,
          body: jsonEncode({'error': 'User already exists'}),
          headers: {'content-type': 'application/json'},
        );
      }

      await userRef.set({
        'name': name,
        'email': email,
        'userKey': userKey,
        'taskIds': <String>[],
        'ip': ip,
        'userAgent': userAgent,
        'createdAt': DateTime.now().toIso8601String(),
      });

      return Response.ok(
        jsonEncode({'userId': userId}),
        headers: {'content-type': 'application/json'},
      );
    } else {
      final newRef = firestore.collection('users').doc();
      await newRef.set({
        'name': name,
        'email': email,
        'userKey': userKey,
        'taskIds': <String>[],
        'ip': ip,
        'userAgent': userAgent,
        'createdAt': DateTime.now().toIso8601String(),
      });

      return Response.ok(
        jsonEncode({'userId': newRef.id}),
        headers: {'content-type': 'application/json'},
      );
    }
  } catch (e, st) {
    print('createUser error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': 'internal server error'}),
      headers: {'content-type': 'application/json'},
    );
  }
}