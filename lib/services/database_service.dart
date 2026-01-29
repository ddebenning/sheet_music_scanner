import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/song.dart';
import '../models/genre.dart';

const String songsBoxName = 'songs';

class DatabaseService {
  late Box<Song> _songsBox;

  Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(GenreAdapter());
    Hive.registerAdapter(SongAdapter());

    _songsBox = await Hive.openBox<Song>(songsBoxName);
  }

  // Create
  Future<void> addSong(Song song) async {
    await _songsBox.put(song.id, song);
  }

  // Read all
  List<Song> getAllSongs() {
    return _songsBox.values.toList();
  }

  // Read by ID
  Song? getSong(String id) {
    return _songsBox.get(id);
  }

  // Read by genre
  List<Song> getSongsByGenre(Genre genre) {
    return _songsBox.values.where((song) => song.genre == genre).toList();
  }

  // Read favorites
  List<Song> getFavorites() {
    return _songsBox.values.where((song) => song.isFavorite).toList();
  }

  // Read recent (last N songs by creation date)
  List<Song> getRecentSongs({int limit = 10}) {
    final songs = _songsBox.values.toList();
    songs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return songs.take(limit).toList();
  }

  // Update
  Future<void> updateSong(Song song) async {
    song.updatedAt = DateTime.now();
    await _songsBox.put(song.id, song);
  }

  // Toggle favorite
  Future<void> toggleFavorite(String id) async {
    final song = _songsBox.get(id);
    if (song != null) {
      song.isFavorite = !song.isFavorite;
      song.updatedAt = DateTime.now();
      await song.save();
    }
  }

  // Delete
  Future<void> deleteSong(String id) async {
    await _songsBox.delete(id);
  }

  // Search
  List<Song> searchSongs(String query) {
    final lowerQuery = query.toLowerCase();
    return _songsBox.values.where((song) {
      return song.title.toLowerCase().contains(lowerQuery) ||
          (song.composer?.toLowerCase().contains(lowerQuery) ?? false) ||
          (song.arranger?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  // Get count by genre
  Map<Genre, int> getGenreCounts() {
    final counts = <Genre, int>{};
    for (final genre in Genre.values) {
      counts[genre] = _songsBox.values.where((s) => s.genre == genre).length;
    }
    return counts;
  }

  // Total count
  int get totalSongs => _songsBox.length;

  // Watch for changes
  Stream<BoxEvent> watchSongs() => _songsBox.watch();
}

// Providers
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

final allSongsProvider = Provider<List<Song>>((ref) {
  return ref.watch(databaseServiceProvider).getAllSongs();
});

final favoriteSongsProvider = Provider<List<Song>>((ref) {
  return ref.watch(databaseServiceProvider).getFavorites();
});

final recentSongsProvider = Provider<List<Song>>((ref) {
  return ref.watch(databaseServiceProvider).getRecentSongs();
});

final genreCountsProvider = Provider<Map<Genre, int>>((ref) {
  return ref.watch(databaseServiceProvider).getGenreCounts();
});

// Notifier for managing songs state with reactivity
class SongsNotifier extends StateNotifier<List<Song>> {
  final DatabaseService _db;

  SongsNotifier(this._db) : super(_db.getAllSongs());

  Future<void> addSong(Song song) async {
    await _db.addSong(song);
    state = _db.getAllSongs();
  }

  Future<void> updateSong(Song song) async {
    await _db.updateSong(song);
    state = _db.getAllSongs();
  }

  Future<void> deleteSong(String id) async {
    await _db.deleteSong(id);
    state = _db.getAllSongs();
  }

  Future<void> toggleFavorite(String id) async {
    await _db.toggleFavorite(id);
    state = _db.getAllSongs();
  }

  void refresh() {
    state = _db.getAllSongs();
  }
}

final songsNotifierProvider =
    StateNotifierProvider<SongsNotifier, List<Song>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return SongsNotifier(db);
});
