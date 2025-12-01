// import 'package:shelf/shelf.dart';
// import 'package:firebase_admin/firebase_admin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<Map<String, List<String>>> logAction(
    app, String? taskId, userId, String action) async {
  if (taskId == null) return {};

  final firestore = FirebaseFirestore.instanceFor(app: app);
  final taskRef = firestore.collection('tasks').doc(taskId);
  final taskDoc = await taskRef.get();

  if (!taskDoc.exists) return {};

  final actionLog = taskDoc.data()?['actionLog'] ?? {};
  final userAction = '$userId-$action-${DateTime.now().toIso8601String()}';
  actionLog[userId] = actionLog[userId] ?? [];
  actionLog[userId].add(userAction);

  await taskRef.set({'actionLog': actionLog}, SetOptions(merge: true));

  return {taskId: actionLog[userId]};
}
