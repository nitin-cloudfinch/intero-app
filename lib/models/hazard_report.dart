import 'package:hive/hive.dart';

part 'hazard_report.g.dart';

/// Status of a hazard report
@HiveType(typeId: 1)
enum ReportStatus {
  @HiveField(0)
  pending,
  
  @HiveField(1)
  acknowledged,
  
  @HiveField(2)
  inProgress,
  
  @HiveField(3)
  fixed,
}

/// Extension for display-friendly status names
extension ReportStatusExtension on ReportStatus {
  String get displayName {
    switch (this) {
      case ReportStatus.pending:
        return 'Pending';
      case ReportStatus.acknowledged:
        return 'Acknowledged';
      case ReportStatus.inProgress:
        return 'In Progress';
      case ReportStatus.fixed:
        return 'Fixed';
    }
  }
}

/// A hazard report submitted by a user
@HiveType(typeId: 0)
class HazardReport extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String mediaPath;
  
  @HiveField(2)
  String transcript;
  
  @HiveField(3)
  final DateTime timestamp;
  
  @HiveField(4)
  final String? location;
  
  @HiveField(5)
  ReportStatus status;
  
  @HiveField(6)
  final String assignedOwner;

  HazardReport({
    required this.id,
    required this.mediaPath,
    required this.transcript,
    required this.timestamp,
    this.location,
    this.status = ReportStatus.pending,
    this.assignedOwner = 'Maintenance Team',
  });
}
