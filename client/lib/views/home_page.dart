import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/media.dart';
import '../providers/media_provider.dart';
import '../widgets/media_card.dart';
import 'add_media_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendingAsyncValue = ref.watch(trendingMediaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Media Tracker', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddMediaPage()));
        },
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text('Trending Now', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            SizedBox(
              height: 350,
              child: trendingAsyncValue.when(
                data: (mediaList) => ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: mediaList.length,
                  itemBuilder: (context, index) {
                    return MediaCard(media: mediaList[index], width: 140, height: 200);
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err')),
              ),
            ),
            _buildCategorySection(context, ref, 'Movies', 'movie'),
            _buildCategorySection(context, ref, 'Series', 'series'),
            _buildCategorySection(context, ref, 'Anime', 'anime'),
            _buildCategorySection(context, ref, 'Novels', 'novel'),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(BuildContext context, WidgetRef ref, String title, String type) {
    final asyncValue = ref.watch(mediaByTypeProvider(type));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 8.0),
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 310,
          child: asyncValue.when(
            data: (mediaList) {
              if (mediaList.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text('No media found in this category.', style: TextStyle(color: Colors.grey)),
                );
              }
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: mediaList.length,
                itemBuilder: (context, index) {
                  return MediaCard(media: mediaList[index], width: 110, height: 160);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
        ),
      ],
    );
  }
}
