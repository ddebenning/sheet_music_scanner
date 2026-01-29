// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'genre.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GenreAdapter extends TypeAdapter<Genre> {
  @override
  final int typeId = 0;

  @override
  Genre read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return Genre.classical;
      case 1:
        return Genre.jazz;
      case 2:
        return Genre.pop;
      case 3:
        return Genre.rock;
      case 4:
        return Genre.folk;
      case 5:
        return Genre.hymnal;
      case 6:
        return Genre.broadway;
      case 7:
        return Genre.film;
      case 8:
        return Genre.other;
      default:
        return Genre.classical;
    }
  }

  @override
  void write(BinaryWriter writer, Genre obj) {
    switch (obj) {
      case Genre.classical:
        writer.writeByte(0);
        break;
      case Genre.jazz:
        writer.writeByte(1);
        break;
      case Genre.pop:
        writer.writeByte(2);
        break;
      case Genre.rock:
        writer.writeByte(3);
        break;
      case Genre.folk:
        writer.writeByte(4);
        break;
      case Genre.hymnal:
        writer.writeByte(5);
        break;
      case Genre.broadway:
        writer.writeByte(6);
        break;
      case Genre.film:
        writer.writeByte(7);
        break;
      case Genre.other:
        writer.writeByte(8);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GenreAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
