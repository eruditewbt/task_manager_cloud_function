// Upload.dart

import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:firebase_admin/firebase_admin.dart';
import 'package:firebase_storage/firebase_storage.dart';

Future<Response> uploadFile(
  App app,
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

    final fileBase64 = body['fileBase64'] as String?;
    final fileName = body['fileName'] as String? ??
        'upload_${DateTime.now().millisecondsSinceEpoch}';

    if (fileBase64 == null) {
      return Response(
        400,
        body: jsonEncode({'error': 'No fileBase64 provided'}),
        headers: {'content-type': 'application/json'},
      );
    }

    final bytes = base64Decode(fileBase64);

    final storage = FirebaseStorage.instanceFor();
    final storageRef = storage.ref('uploads/$fileName');
    await storageRef.putData(bytes);

    final publicUrl = await storageRef.getDownloadURL();

    return Response.ok(
      jsonEncode({'uri': publicUrl, 'name': fileName}),
      headers: {'content-type': 'application/json'},
    );
  } catch (e, st) {
    print('uploadFile error: $e\n$st');
    return Response.internalServerError(
      body: jsonEncode({'error': e.toString()}),
      headers: {'content-type': 'application/json'},
    );
  }
}