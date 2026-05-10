import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:server/db/database.dart';
import 'package:server/routes/api_router.dart';

void main(List<String> args) async {
  // Initialize Database
  DatabaseHelper().init();
  print('Database initialized.');

  // Initialize Router
  final apiRouter = ApiRouter();

  // Setup Middleware Pipeline
  final handler = const Pipeline()
      .addMiddleware(corsHeaders())
      .addMiddleware((innerHandler) => (Request request) {
        if (request.method == 'OPTIONS') {
          return Response.ok('');
        }
        return innerHandler(request);
      })
      .addMiddleware(logRequests())
      .addHandler(apiRouter.router.call);

  // Use any available host or IPv4 localhost
  final ip = InternetAddress.anyIPv4;
  final port = int.parse(Platform.environment['PORT'] ?? '8080');

  // Start the server
  final server = await serve(handler, ip, port);
  print('Server listening on port ${server.port}');

  // Handle termination signals to properly dispose of the DB
  ProcessSignal.sigint.watch().listen((signal) {
    DatabaseHelper().dispose();
    print('Database disposed.');
    exit(0);
  });
}
