import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/calendar_service.dart';

class CalendarController {
  final CalendarService _calendarService = CalendarService();

  Router get router {
    final router = Router();

    router.post('/add', _addEntry);
    router.get('/<userId>', _getUserEntries);
    router.delete('/<entryId>', _deleteEntry);

    return router;
  }

  Future<Response> _addEntry(Request request) async {
    final userId = request.context['userId'] as int?;
    if (userId == null) {
      return Response.forbidden(jsonEncode({'error': 'Unauthorized'}));
    }

    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);

      final mediaId = data['media_id'];
      final date = data['date'];
      final status = data['status'];

      if (mediaId == null || date == null || status == null) {
        return Response.badRequest(body: jsonEncode({'error': 'Missing required fields'}));
      }

      final entry = _calendarService.addCalendarEntry(userId, mediaId, date, status);

      return Response.ok(
        jsonEncode({'message': 'Calendar entry added', 'entry': entry.toMap()}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
    }
  }

  Future<Response> _getUserEntries(Request request, String userIdStr) async {
    // Note: The userId in the URL might be different from the logged in user, 
    // depending on if lists are public. Let's assume lists are public, but adding requires auth.
    final userId = int.tryParse(userIdStr);
    if (userId == null) {
      return Response.badRequest(body: jsonEncode({'error': 'Invalid user ID'}));
    }

    final entries = _calendarService.getCalendarEntriesForUser(userId);

    return Response.ok(
      jsonEncode(entries.map((e) => e.toMap()).toList()),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Future<Response> _deleteEntry(Request request, String entryIdStr) async {
    final userId = request.context['userId'] as int?;
    if (userId == null) {
      return Response.forbidden(jsonEncode({'error': 'Unauthorized'}));
    }

    final entryId = int.tryParse(entryIdStr);
    if (entryId == null) {
      return Response.badRequest(body: jsonEncode({'error': 'Invalid entry ID'}));
    }

    final success = _calendarService.deleteCalendarEntry(entryId, userId);

    if (success) {
      return Response.ok(jsonEncode({'message': 'Entry deleted'}), headers: {'Content-Type': 'application/json'});
    } else {
      return Response.notFound(jsonEncode({'error': 'Entry not found or unauthorized'}));
    }
  }
}
