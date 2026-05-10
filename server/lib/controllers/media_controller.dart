import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/media_service.dart';
import '../models/media.dart';

class MediaController {
  final MediaService _mediaService = MediaService();

  Router get publicRouter {
    final router = Router();

    router.get('/', _getAllMedia);
    router.get('/<id>', _getMediaById);

    return router;
  }

  Router get protectedRouter {
    final router = Router();
    
    router.post('/', _addMedia);
    router.delete('/<id>', _deleteMedia);
    router.post('/status/update', _updateMediaStatus);

    return router;
  }

  Future<Response> _getAllMedia(Request request) async {
    final queryParams = request.url.queryParameters;
    
    final type = queryParams['type'];
    final yearStr = queryParams['year'];
    final search = queryParams['search'];

    final year = yearStr != null ? int.tryParse(yearStr) : null;

    final mediaList = _mediaService.getAllMedia(type: type, year: year, search: search);

    return Response.ok(
      jsonEncode(mediaList.map((m) => m.toMap()).toList()),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Future<Response> _getMediaById(Request request, String id) async {
    final mediaId = int.tryParse(id);
    if (mediaId == null) {
      return Response.badRequest(body: jsonEncode({'error': 'Invalid ID format'}));
    }

    final media = _mediaService.getMediaById(mediaId);
    if (media == null) {
      return Response.notFound(jsonEncode({'error': 'Media not found'}));
    }

    return Response.ok(
      jsonEncode(media.toMap()),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Future<Response> _updateMediaStatus(Request request) async {
    // Requires Auth, user_id should be in context
    final userId = request.context['userId'] as int?;
    if (userId == null) {
      return Response.forbidden(jsonEncode({'error': 'Unauthorized'}));
    }

    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);

      final mediaId = data['media_id'];
      final status = data['status']; // watchlist, wishlist, watched, skipped

      if (mediaId == null || status == null) {
        return Response.badRequest(body: jsonEncode({'error': 'Missing media_id or status'}));
      }

      if (status == 'none') {
        _mediaService.removeMediaStatus(userId, mediaId);
        return Response.ok(
          jsonEncode({'message': 'Status removed'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final result = _mediaService.updateMediaStatus(userId, mediaId, status);

      return Response.ok(
        jsonEncode({'message': 'Status updated', 'status': result.toMap()}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
    }
  }

  Future<Response> _addMedia(Request request) async {
    final userId = request.context['userId'] as int?;
    if (userId == null) {
      return Response.forbidden(jsonEncode({'error': 'Unauthorized'}));
    }

    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);

      final title = data['title'];
      final type = data['type'];
      final yearStr = data['year'];
      final imageUrl = data['image_url'];
      final description = data['description'];

      if (title == null || type == null) {
        return Response.badRequest(body: jsonEncode({'error': 'Title and Type are required'}));
      }

      final media = Media(
        title: title,
        type: type,
        year: yearStr != null ? int.tryParse(yearStr.toString()) : null,
        imageUrl: imageUrl,
        description: description,
      );

      final newMedia = _mediaService.addMedia(media);

      return Response.ok(
        jsonEncode({'message': 'Media created successfully', 'media': newMedia.toMap()}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
    }
  }

  Future<Response> _deleteMedia(Request request, String id) async {
    final userId = request.context['userId'] as int?;
    if (userId == null) {
      return Response.forbidden(jsonEncode({'error': 'Unauthorized'}));
    }

    final mediaId = int.tryParse(id);
    if (mediaId == null) {
      return Response.badRequest(body: jsonEncode({'error': 'Invalid ID format'}));
    }

    try {
      _mediaService.deleteMedia(mediaId);
      return Response.ok(
        jsonEncode({'message': 'Media deleted successfully'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
    }
  }

  // Used to expose user specific lists
  Router get userListsRouter {
    final router = Router();
    router.get('/<id>/watchlist', (Request request, String id) => _getUserList(request, id, 'watchlist'));
    router.get('/<id>/wishlist', (Request request, String id) => _getUserList(request, id, 'wishlist'));
    router.get('/<id>/watched', (Request request, String id) => _getUserList(request, id, 'watched'));
    router.get('/<id>/skipped', (Request request, String id) => _getUserList(request, id, 'skipped'));
    return router;
  }

  Future<Response> _getUserList(Request request, String userIdStr, String status) async {
    final userId = int.tryParse(userIdStr);
    if (userId == null) {
      return Response.badRequest(body: jsonEncode({'error': 'Invalid user ID'}));
    }

    final mediaList = _mediaService.getUserMediaList(userId, status);

    return Response.ok(
      jsonEncode(mediaList.map((m) => m.toMap()).toList()),
      headers: {'Content-Type': 'application/json'},
    );
  }
}
