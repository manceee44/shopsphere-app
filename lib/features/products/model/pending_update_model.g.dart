// GENERATED MANUALLY - Hive TypeAdapter for PendingUpdateModel

part of 'pending_update_model.dart';

class PendingUpdateModelAdapter extends TypeAdapter<PendingUpdateModel> {
  @override
  final int typeId = 1;

  @override
  PendingUpdateModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PendingUpdateModel(
      productId: fields[0] as int,
      title: fields[1] as String,
      price: fields[2] as double,
      synced: fields[3] as bool,
      retryCount: fields[4] as int,
      createdAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PendingUpdateModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.synced)
      ..writeByte(4)
      ..write(obj.retryCount)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingUpdateModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
