// Secure.dart

import 'package:firebase_admin/firebase_admin.dart';
import 'package:shelf/shelf.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

final String? _secret = Platform.environment['SECRET_KEY'];

Future<Map<String, dynamic>?> validateRequest(
  app,
  Request req,
  String route,
) async {
  try {
    final headers = req.headers;
    final ip = headers['x-forwarded-for'] ??
        (req.context['shelf.io.connection_info'] is HttpConnectionInfo
            ? (req.context['shelf.io.connection_info'] as HttpConnectionInfo)
                .remoteAddress
                .address
            : null);
    final userAgent = headers['user-agent'];
    final token = headers['token'];
    final userIdHeader = headers['user_id'];
    final userKeyHeader = headers['user_key'];

    if (_secret == null ||
        token != _secret ||
        ip == null ||
        userAgent == null) {
      return null;
    }

    if (route == 'create-user') {
      return <String, dynamic>{};
    }

    if (userIdHeader == null || userKeyHeader == null) {
      return null;
    }

    final firestore = FirebaseFirestore.instanceFor(app: app);
    final docRef = firestore.collection('users').doc(userIdHeader);
    final docSnap = await docRef.get();

    if (!docSnap.exists) {
      return null;
    }

    final data = docSnap.data() as Map<String, dynamic>?;

    if (data == null) return null;

    if (data['userKey'] != userKeyHeader ||
        data['ip'] != ip ||
        data['userAgent'] != userAgent) {
      return null;
    }

    data['id'] = userIdHeader;
    return data;
  } catch (e, st) {
    print('validateRequest error: $e\n$st');
    return null;
  }
}
