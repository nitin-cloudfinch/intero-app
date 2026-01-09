import 'package:hive_flutter/hive_flutter.dart';
import '../models/hazard_report.dart';

/// Service for managing hazard reports with local persistence
class ReportService {
  static const String _boxName = 'hazard_reports';
  static Box<HazardReport>? _box;

  /// Initialize Hive and open the reports box
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(HazardReportAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ReportStatusAdapter());
    }
    
    _box = await Hive.openBox<HazardReport>(_boxName);
  }

  /// Get the reports box
  static Box<HazardReport> get box {
    if (_box == null) {
      throw StateError('ReportService not initialized. Call init() first.');
    }
    return _box!;
  }

  /// Save a new report (offline-first - saves immediately)
  static Future<void> saveReport(HazardReport report) async {
    await box.put(report.id, report);
  }

  /// Get all reports sorted by timestamp (newest first)
  static List<HazardReport> getReports() {
    final reports = box.values.toList();
    reports.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return reports;
  }

  /// Get recent reports for home screen
  static List<HazardReport> getRecentReports({int limit = 3}) {
    return getReports().take(limit).toList();
  }

  /// Get a specific report by ID
  static HazardReport? getReport(String id) {
    return box.get(id);
  }

  /// Update the status of a report
  static Future<void> updateStatus(String id, ReportStatus status) async {
    final report = box.get(id);
    if (report != null) {
      report.status = status;
      await report.save();
    }
  }

  /// Update the transcript of a report
  static Future<void> updateTranscript(String id, String transcript) async {
    final report = box.get(id);
    if (report != null) {
      report.transcript = transcript;
      await report.save();
    }
  }

  /// Delete a report
  static Future<void> deleteReport(String id) async {
    await box.delete(id);
  }

  /// Watch for changes to reports (for reactive UI)
  static Stream<BoxEvent> watchReports() {
    return box.watch();
  }
}
