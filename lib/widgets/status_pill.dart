import 'package:flutter/material.dart';

/// Widget components for status pills with color-coded states
class StatusPill extends StatelessWidget {
  final String status;
  
  const StatusPill({super.key, required this.status});

  Color get _backgroundColor {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFF3D3D5C);
      case 'acknowledged':
        return const Color(0xFF1E3A5F);
      case 'in progress':
        return const Color(0xFF5C3D1E);
      case 'fixed':
        return const Color(0xFF1E5C3D);
      default:
        return const Color(0xFF3D3D5C);
    }
  }

  Color get _textColor {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFF9999BB);
      case 'acknowledged':
        return const Color(0xFF66B2FF);
      case 'in progress':
        return const Color(0xFFFFB366);
      case 'fixed':
        return const Color(0xFF66FF99);
      default:
        return const Color(0xFF9999BB);
    }
  }

  IconData get _icon {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule;
      case 'acknowledged':
        return Icons.check_circle_outline;
      case 'in progress':
        return Icons.engineering;
      case 'fixed':
        return Icons.check_circle;
      default:
        return Icons.schedule;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 14, color: _textColor),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: _textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
