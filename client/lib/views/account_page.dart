import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/media.dart';

import '../widgets/media_card2.dart';
import '../providers/auth_provider.dart';
import '../providers/media_provider.dart';

final userListProvider = FutureProvider.family<List<Media>, String>((ref, listType) async {
  final api = ref.read(apiServiceProvider);
  final user = ref.read(authProvider).user;
  if (user == null) return [];
  return api.getUserList(user.id, listType);
});

class AccountPage extends ConsumerWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.deepPurpleAccent,
              child: Text(
                user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(user?.name ?? 'Guest', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(user?.email ?? 'Not logged in', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profile'),
            ),
            const SizedBox(height: 30),
            
            // _buildUserListSection(context, ref, 'Watchlist', 'watchlist'),
            _buildUserListSection(context, ref, 'Wishlist', 'wishlist'),
            // _buildUserListSection(context, ref, 'Watched', 'watched'),
            _buildUserListSection(context, ref, 'Skipped', 'skipped'),
          ],
        ),
      ),
    );
  }

  Widget _buildUserListSection(BuildContext context, WidgetRef ref, String title, String status) {
    final asyncValue = ref.watch(userListProvider(status));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(onPressed: () {}, child: const Text('See All')),
            ],
          ),
        ),
        SizedBox(
          height: 310,
          child: asyncValue.when(
            data: (mediaList) {
              if (mediaList.isEmpty) {
                return const Center(child: Text('List is empty', style: TextStyle(color: Colors.grey)));
              }
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: mediaList.length,
                itemBuilder: (context, index) {
                  return MediaCard2(media: mediaList[index], width: 110, height: 160);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
        ),
        const Divider(color: Colors.white12),
      ],
    );
  }
}
