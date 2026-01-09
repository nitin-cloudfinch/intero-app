import 'dart:async';
import '../models/hazard_report.dart';
import 'report_service.dart';

/// Simulates status updates for hazard reports
/// In production, this would be replaced by actual backend push notifications
class StatusSimulator {
  static final Map<String, Timer?> _timers = {};
  static Function(String reportId, ReportStatus newStatus)? onStatusUpdate;

  /// Start simulating status progression for a report
  static void startSimulation(String reportId) {
    // Cancel any existing timer for this report
    _timers[reportId]?.cancel();

    // Schedule status transitions
    // pending -> acknowledged (5 seconds)
    _timers[reportId] = Timer(const Duration(seconds: 5), () async {
      await _updateStatus(reportId, ReportStatus.acknowledged);
      
      // acknowledged -> inProgress (10 seconds after acknowledged)
      _timers[reportId] = Timer(const Duration(seconds: 10), () async {
        await _updateStatus(reportId, ReportStatus.inProgress);
        
        // inProgress -> fixed (15 seconds after inProgress)
        _timers[reportId] = Timer(const Duration(seconds: 15), () async {
          await _updateStatus(reportId, ReportStatus.fixed);
          _timers.remove(reportId);
        });
      });
    });
  }

  static Future<void> _updateStatus(String reportId, ReportStatus status) async {
    await ReportService.updateStatus(reportId, status);
    onStatusUpdate?.call(reportId, status);
  }

  /// Stop simulation for a specific report
  static void stopSimulation(String reportId) {
    _timers[reportId]?.cancel();
    _timers.remove(reportId);
  }

  /// Stop all simulations
  static void stopAll() {
    for (final timer in _timers.values) {
      timer?.cancel();
    }
    _timers.clear();
  }
}
