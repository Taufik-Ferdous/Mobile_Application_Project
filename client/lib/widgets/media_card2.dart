import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/media.dart';
import '../providers/media_provider.dart';
import '../views/account_page.dart';

class MediaCard2 extends ConsumerWidget {
  final Media media;
  final double? width;
  final double? height;
  final bool isGrid;

  const MediaCard2({
    Key? key,
    required this.media,
    this.width = 140,
    this.height = 210,
    this.isGrid = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: isGrid ? double.infinity : width,
      margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(right: 16, bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isGrid) Expanded(child: _buildImageStack(context, ref)) else _buildImageStack(context, ref),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  media.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        media.type.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (media.year != null)
                      Text(
                        media.year.toString(),
                        style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                  ],
                ),
                if (media.description != null && media.description!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    media.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Colors.grey[400], height: 1.3),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageStack(BuildContext context, WidgetRef ref) {
    return Stack(
      fit: isGrid ? StackFit.expand : StackFit.loose,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: media.imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: media.imageUrl!,
                  width: isGrid ? double.infinity : width,
                  height: isGrid ? double.infinity : height,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: isGrid ? double.infinity : width,
                    height: isGrid ? double.infinity : height,
                    color: Colors.grey[800],
                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: isGrid ? double.infinity : width,
                    height: isGrid ? double.infinity : height,
                    color: Colors.grey[800],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                )
              : Container(
                  width: isGrid ? double.infinity : width,
                  height: isGrid ? double.infinity : height,
                  color: Colors.grey[800],
                  child: const Icon(Icons.movie, color: Colors.grey, size: 40),
                ),
        ),
        // Top Right Actions
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                // _buildActionIcon(context, ref, Icons.bookmark_add, 'wishlist', Colors.orangeAccent),
                // const SizedBox(height: 4),
                // _buildActionIcon(context, ref, Icons.play_circle, 'watching', Colors.greenAccent),
                // const SizedBox(height: 4),
                // _buildActionIcon(context, ref, Icons.do_not_disturb_on, 'skipped', Colors.redAccent),
                // const SizedBox(height: 4),
                _buildActionIcon(context, ref, Icons.remove_circle_outline, 'none', Colors.grey),
              ],
            ),
          ),
        ),
        // Top Left Delete
        // Positioned(
        //   top: 8,
        //   left: 8,
        //   child: GestureDetector(
        //     onTap: () => _confirmDelete(context, ref),
        //     child: Container(
        //       padding: const EdgeInsets.all(4),
        //       decoration: BoxDecoration(
        //         color: Colors.black.withOpacity(0.7),
        //         shape: BoxShape.circle,
        //       ),
        //       child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Media'),
        content: Text('Are you sure you want to completely delete "${media.title}" from the server?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await ref.read(apiServiceProvider).deleteMedia(media.id!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Media deleted')));
          ref.invalidate(trendingMediaProvider);
          ref.invalidate(mediaByTypeProvider);
          ref.invalidate(searchResultsProvider);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
        }
      }
    }
  }

  Widget _buildActionIcon(BuildContext context, WidgetRef ref, IconData icon, String status, Color color) {
    return GestureDetector(
      onTap: () async {
        try {
          await ref.read(apiServiceProvider).updateMediaStatus(media.id, status);
          if (context.mounted) {
            if (status == 'none') {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status cleared')));
              ref.invalidate(userListProvider('wishlist'));
              ref.invalidate(userListProvider('watching'));
              ref.invalidate(userListProvider('skipped'));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to $status')));
              ref.invalidate(userListProvider(status)); // Update profile page
            }
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
