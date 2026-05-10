import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/media.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider((ref) => ApiService());

final trendingMediaProvider = FutureProvider<List<Media>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getTrending();
});

final mediaByTypeProvider = FutureProvider.family<List<Media>, String>((ref, type) async {
  final api = ref.read(apiServiceProvider);
  return api.getMediaByType(type);
});

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void update(String value) => state = value;
}
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchTypeNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void update(String value) => state = value;
}
final searchTypeProvider = NotifierProvider<SearchTypeNotifier, String>(SearchTypeNotifier.new);

final searchResultsProvider = FutureProvider<List<Media>>((ref) async {
  final api = ref.read(apiServiceProvider);
  final type = ref.watch(searchTypeProvider);
  final query = ref.watch(searchQueryProvider);
  
  // Debounce logic: delay before fetching
  await Future.delayed(const Duration(milliseconds: 500));
  
  final results = await api.searchMedia(type: type, query: query);
  return results;
});
