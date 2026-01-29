import 'package:hive/hive.dart';
import 'genre.dart';

part 'song.g.dart';

@HiveType(typeId: 1)
class Song extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? composer;

  @HiveField(3)
  String? arranger;

  @HiveField(4)
  Genre genre;

  @HiveField(5)
  List<String> imagePaths;

  @HiveField(6)
  String? pdfPath;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  DateTime updatedAt;

  @HiveField(9)
  bool isFavorite;

  @HiveField(10)
  String? cloudId;

  Song({
    required this.id,
    required this.title,
    this.composer,
    this.arranger,
    required this.genre,
    required this.imagePaths,
    this.pdfPath,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
    this.cloudId,
  });

  Song copyWith({
    String? id,
    String? title,
    String? composer,
    String? arranger,
    Genre? genre,
    List<String>? imagePaths,
    String? pdfPath,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
    String? cloudId,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      composer: composer ?? this.composer,
      arranger: arranger ?? this.arranger,
      genre: genre ?? this.genre,
      imagePaths: imagePaths ?? this.imagePaths,
      pdfPath: pdfPath ?? this.pdfPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      cloudId: cloudId ?? this.cloudId,
    );
  }
}
