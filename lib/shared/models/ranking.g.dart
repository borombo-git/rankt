// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ranking.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RankingAdapter extends TypeAdapter<Ranking> {
  @override
  final int typeId = 2;

  @override
  Ranking read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Ranking(
      id: fields[0] as String,
      title: fields[1] as String,
      category: fields[2] as RankCategory,
      items: (fields[3] as List).cast<RankItem>(),
      query: fields[4] as String,
      date: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Ranking obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.items)
      ..writeByte(4)
      ..write(obj.query)
      ..writeByte(5)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
