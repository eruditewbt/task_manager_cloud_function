import 'dart:io';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf/shelf.dart';
import 'package:task_manager_cloud_function/main.dart' as app;

Middleware _errorMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
      try {
        return await innerHandler(request);
      } catch (e, st) {
        // Always print full details to console for local debugging
        print('Unhandled exception while handling request: $e\n$st');

        // Return detailed response in local dev; remove details in production
        final showDetails = Platform.environment['DEV'] == 'true';
        final body = showDetails
            ? '{"error":"internal server error","details":"${Uri.encodeComponent(e.toString())}","stack":"${Uri.encodeComponent(st.toString())}"}'
            : '{"error":"internal server error"}';

        return Response.internalServerError(
          body: body,
          headers: {'content-type': 'application/json'},
        );
      }
    };
  };
}

Future<void> main() async {
  // Pipeline with request logging and error middleware
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_errorMiddleware())
      .addHandler(app.handler);

  final server = await io.serve(handler, InternetAddress.loopbackIPv4, 8080);
  print('Server listening on http://${server.address.host}:${server.port}');
}
