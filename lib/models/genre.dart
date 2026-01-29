import 'package:hive/hive.dart';

part 'genre.g.dart';

@HiveType(typeId: 0)
enum Genre {
  @HiveField(0)
  classical('Classical', 'Classical music compositions'),

  @HiveField(1)
  jazz('Jazz', 'Jazz standards and compositions'),

  @HiveField(2)
  pop('Pop', 'Popular music'),

  @HiveField(3)
  rock('Rock', 'Rock and alternative'),

  @HiveField(4)
  folk('Folk', 'Folk and traditional'),

  @HiveField(5)
  hymnal('Hymnal', 'Religious and spiritual'),

  @HiveField(6)
  broadway('Broadway', 'Musical theater'),

  @HiveField(7)
  film('Film', 'Movie soundtracks'),

  @HiveField(8)
  other('Other', 'Other genres');

  const Genre(this.displayName, this.description);

  final String displayName;
  final String description;
}
