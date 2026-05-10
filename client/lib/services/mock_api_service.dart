import '../models/media.dart';
import '../models/calendar_entry.dart';

class MockApiService {
  static final List<Media> _mockMedia = [
    Media(id: 1, title: 'Inception', type: 'movie', year: 2010, imageUrl: 'https://image.tmdb.org/t/p/w500/9gk7adHYeDvHkCSEqAvQNLV5Uge.jpg', description: 'A thief who steals corporate secrets...'),
    Media(id: 2, title: 'Breaking Bad', type: 'series', year: 2008, imageUrl: 'https://image.tmdb.org/t/p/w500/ggFHVNu6YYI5L9pCfOacjizRGt.jpg', description: 'A high school chemistry teacher...'),
    Media(id: 3, title: 'Attack on Titan', type: 'anime', year: 2013, imageUrl: 'https://image.tmdb.org/t/p/w500/hTP1DtLGFamjfu8WqjnuQdP1n4i.jpg', description: 'Centuries ago, mankind was slaughtered to near extinction...'),
    Media(id: 4, title: 'Dune', type: 'novel', year: 1965, imageUrl: 'https://covers.openlibrary.org/b/id/10521270-L.jpg', description: 'Set on the desert planet Arrakis...'),
    Media(id: 5, title: 'The Matrix', type: 'movie', year: 1999, imageUrl: 'https://image.tmdb.org/t/p/w500/f89U3ADr1oiB1s9GdalBl1PUrNc.jpg', description: 'A computer hacker learns from mysterious rebels...'),
    Media(id: 6, title: 'Stranger Things', type: 'series', year: 2016, imageUrl: 'https://image.tmdb.org/t/p/w500/49WJfeN0moxb9IPfGn8TJqDfEjT.jpg', description: 'When a young boy vanishes...'),
  ];

  static final List<CalendarEntry> _mockCalendar = [
    CalendarEntry(id: 1, mediaId: 1, date: DateTime.now().toIso8601String(), status: 'watched', title: 'Inception', type: 'movie'),
    CalendarEntry(id: 2, mediaId: 3, date: DateTime.now().add(const Duration(days: 1)).toIso8601String(), status: 'planned', title: 'Attack on Titan', type: 'anime'),
  ];

  Future<List<Media>> getTrending() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockMedia.take(4).toList();
  }

  Future<List<Media>> getMediaByType(String type) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockMedia.where((m) => m.type == type).toList();
  }

  Future<List<Media>> searchMedia({String? type, int? year}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockMedia.where((m) {
      bool matches = true;
      if (type != null && type != 'All') matches = matches && m.type == type.toLowerCase();
      if (year != null) matches = matches && m.year == year;
      return matches;
    }).toList();
  }

  Future<List<CalendarEntry>> getCalendarEntries() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockCalendar;
  }

  Future<List<Media>> getUserList(String listType) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // For mock purposes, return different slices based on listType
    if (listType == 'watched') return [_mockMedia[0], _mockMedia[4]];
    if (listType == 'watchlist') return [_mockMedia[1], _mockMedia[3]];
    return [_mockMedia[2]];
  }
}
