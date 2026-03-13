// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rank_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RankItemAdapter extends TypeAdapter<RankItem> {
  @override
  final int typeId = 1;

  @override
  RankItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RankItem(
      rank: fields[0] as int,
      name: fields[1] as String,
      description: fields[2] as String,
      rating: fields[3] as double?,
      imageQuery: fields[4] as String?,
      imageUrl: fields[5] as String?,
      tags: (fields[6] as List).cast<String>(),
      metadata: (fields[7] as Map).cast<String, String>(),
    );
  }

  @override
  void write(BinaryWriter writer, RankItem obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.rank)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.rating)
      ..writeByte(4)
      ..write(obj.imageQuery)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.tags)
      ..writeByte(7)
      ..write(obj.metadata);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
