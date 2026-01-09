// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hazard_report.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HazardReportAdapter extends TypeAdapter<HazardReport> {
  @override
  final int typeId = 0;

  @override
  HazardReport read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HazardReport(
      id: fields[0] as String,
      mediaPath: fields[1] as String,
      transcript: fields[2] as String,
      timestamp: fields[3] as DateTime,
      location: fields[4] as String?,
      status: fields[5] as ReportStatus,
      assignedOwner: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, HazardReport obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.mediaPath)
      ..writeByte(2)
      ..write(obj.transcript)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.location)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.assignedOwner);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HazardReportAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ReportStatusAdapter extends TypeAdapter<ReportStatus> {
  @override
  final int typeId = 1;

  @override
  ReportStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReportStatus.pending;
      case 1:
        return ReportStatus.acknowledged;
      case 2:
        return ReportStatus.inProgress;
      case 3:
        return ReportStatus.fixed;
      default:
        return ReportStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, ReportStatus obj) {
    switch (obj) {
      case ReportStatus.pending:
        writer.writeByte(0);
        break;
      case ReportStatus.acknowledged:
        writer.writeByte(1);
        break;
      case ReportStatus.inProgress:
        writer.writeByte(2);
        break;
      case ReportStatus.fixed:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
