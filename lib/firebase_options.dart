import 'dart:io';
import 'dart:convert';
import 'package:firebase_admin/firebase_admin.dart';
import 'package:functions_framework/functions_framework.dart';
// Future<App> initFirebaseAdmin() async {
    

//   // Try to use ADC (Google Application Default Credentials).
//   final credential = Credentials.applicationDefault();
//   if (credential == null) {
//     // Helpful error: tell developer how to provide credentials
//     throw Exception(
//       'No application default credentials found. '
//       'Set the environment variable GOOGLE_APPLICATION_CREDENTIALS to the path of your service account JSON '
//       'or run `gcloud auth application-default login`.',
//     );
//   }

//   // Optional: read project id from the JSON file if you really need projectId stored locally.
//   String? projectId;
//   final saPath = Platform.environment['GOOGLE_APPLICATION_CREDENTIALS'];
//   if (saPath != null && File(saPath).existsSync()) {
//     try {
//       final map =
//           jsonDecode(File(saPath).readAsStringSync()) as Map<String, dynamic>;
//       projectId = map['project_id'] as String?;
//     } catch (_) {}
//   }

//   final options = AppOptions(
//     credential: credential,
//     projectId: projectId,
//   );

//   try {
//     return admin.initializeApp(options);
//   } catch (e) {
//     // if already initialized, return the existing app
//     try {
//       return admin.app()!;
//     } catch (_) {
//       rethrow;
//     }
//   }
// }


// Future<FirebaseApp> initFirebaseAdmin() async {
//   return FirebaseApp.initializeApp(
//     FirebaseOptions(
//       apiKey: 'your-api-key',
//       appId: 'your-app-id',
//       messagingSenderId: 'your-messaging-sender-id',
//       projectId: 'your-project-id',
//     ),
//   );
// }

