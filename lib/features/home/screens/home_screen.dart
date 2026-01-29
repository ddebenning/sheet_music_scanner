import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/genre.dart';
import '../../../services/database_service.dart';
import '../widgets/recent_scans_widget.dart';
import '../widgets/genre_stats_widget.dart';
import '../widgets/favorites_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(songsNotifierProvider);
    final recentSongs = songs.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final favorites = songs.where((s) => s.isFavorite).toList();
    final genreCounts = <Genre, int>{};
    for (final genre in Genre.values) {
      genreCounts[genre] = songs.where((s) => s.genre == genre).length;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sheet Music Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              context.go('/library');
            },
          ),
        ],
      ),
      body: songs.isEmpty
          ? _buildEmptyState(context)
          : RefreshIndicator(
              onRefresh: () async {
                ref.read(songsNotifierProvider.notifier).refresh();
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildQuickStats(songs.length, favorites.length),
                  const SizedBox(height: 24),
                  if (recentSongs.isNotEmpty) ...[
                    RecentScansWidget(songs: recentSongs.take(5).toList()),
                    const SizedBox(height: 24),
                  ],
                  if (favorites.isNotEmpty) ...[
                    FavoritesWidget(favorites: favorites.take(4).toList()),
                    const SizedBox(height: 24),
                  ],
                  GenreStatsWidget(genreCounts: genreCounts),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/scan'),
        icon: const Icon(Icons.document_scanner),
        label: const Text('Scan'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.library_music_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Your Music Library is Empty',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Start scanning your sheet music to build your digital collection',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/scan'),
              icon: const Icon(Icons.document_scanner),
              label: const Text('Scan Your First Song'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(int totalSongs, int favoritesCount) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.music_note,
            label: 'Total Songs',
            value: totalSongs.toString(),
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.favorite,
            label: 'Favorites',
            value: favoritesCount.toString(),
            color: Colors.red,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
