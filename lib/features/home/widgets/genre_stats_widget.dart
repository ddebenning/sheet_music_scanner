import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../models/genre.dart';

class GenreStatsWidget extends StatelessWidget {
  final Map<Genre, int> genreCounts;

  const GenreStatsWidget({super.key, required this.genreCounts});

  @override
  Widget build(BuildContext context) {
    final nonEmptyGenres = genreCounts.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (nonEmptyGenres.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'By Genre',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: nonEmptyGenres.map((entry) {
            return _GenreChip(
              genre: entry.key,
              count: entry.value,
              onTap: () => context.go('/library'),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _GenreChip extends StatelessWidget {
  final Genre genre;
  final int count;
  final VoidCallback onTap;

  const _GenreChip({
    required this.genre,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: CircleAvatar(
        backgroundColor: _getGenreColor(genre),
        child: Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      label: Text(genre.displayName),
      onPressed: onTap,
    );
  }

  Color _getGenreColor(Genre genre) {
    switch (genre) {
      case Genre.classical:
        return Colors.deepPurple;
      case Genre.jazz:
        return Colors.blue;
      case Genre.pop:
        return Colors.pink;
      case Genre.rock:
        return Colors.red;
      case Genre.folk:
        return Colors.green;
      case Genre.hymnal:
        return Colors.amber;
      case Genre.broadway:
        return Colors.orange;
      case Genre.film:
        return Colors.teal;
      case Genre.other:
        return Colors.grey;
    }
  }
}
