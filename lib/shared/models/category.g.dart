// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RankCategoryAdapter extends TypeAdapter<RankCategory> {
  @override
  final int typeId = 0;

  @override
  RankCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RankCategory.books;
      case 1:
        return RankCategory.movies;
      case 2:
        return RankCategory.songs;
      case 3:
        return RankCategory.places;
      case 4:
        return RankCategory.games;
      case 5:
        return RankCategory.restaurants;
      case 6:
        return RankCategory.general;
      default:
        return RankCategory.books;
    }
  }

  @override
  void write(BinaryWriter writer, RankCategory obj) {
    switch (obj) {
      case RankCategory.books:
        writer.writeByte(0);
        break;
      case RankCategory.movies:
        writer.writeByte(1);
        break;
      case RankCategory.songs:
        writer.writeByte(2);
        break;
      case RankCategory.places:
        writer.writeByte(3);
        break;
      case RankCategory.games:
        writer.writeByte(4);
        break;
      case RankCategory.restaurants:
        writer.writeByte(5);
        break;
      case RankCategory.general:
        writer.writeByte(6);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
