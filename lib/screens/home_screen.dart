import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/hazard_report.dart';
import '../services/report_service.dart';
import '../services/auth_service.dart';
import 'camera_screen.dart';
import 'feed_screen.dart';
import 'login_screen.dart';
import 'voice_only_screen.dart';
import 'text_report_screen.dart';

/// Home screen with main CTA and recent activity
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  List<HazardReport> _recentReports = [];
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _loadRecentReports();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadRecentReports() {
    setState(() {
      _recentReports = ReportService.getRecentReports(limit: 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              // Header
              _buildHeader(),
              
              // Main CTA
              Expanded(
                child: Center(
                  child: _buildMainCTA(),
                ),
              ),
              
              // Recent Activity
              if (_recentReports.isNotEmpty) ...[
                _buildRecentActivity(),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Intero',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Safety OS',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        Row(
          children: [
            if (_recentReports.isNotEmpty)
              GestureDetector(
                onTap: _navigateToFeed,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.list_alt,
                        size: 18,
                        color: Color(0xFF00D9FF),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Feed',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _handleLogout,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.logout,
                  size: 20,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMainCTA() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Expandable radial menu
        SizedBox(
          width: 320,
          height: 320,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Radial options (Camera, Voice, Text)
              ..._buildRadialOptions(),
              
              // Main center button
              _buildCenterButton(),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _isExpanded ? 'Choose input method' : 'Tap to report a hazard',
            key: ValueKey(_isExpanded),
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildRadialOptions() {
    final options = [
      _RadialOption(
        icon: Icons.camera_alt,
        label: 'Camera',
        angle: -90, // Top
        color: const Color(0xFF00D9FF),
        onTap: _startCameraReporting,
      ),
      _RadialOption(
        icon: Icons.mic,
        label: 'Voice',
        angle: 30, // Bottom right
        color: const Color(0xFF7C4DFF),
        onTap: _startVoiceReporting,
      ),
      _RadialOption(
        icon: Icons.keyboard,
        label: 'Text',
        angle: 150, // Bottom left
        color: const Color(0xFF00E676),
        onTap: _startTextReporting,
      ),
    ];

    return options.map((option) {
      final radians = option.angle * (pi / 180);
      final radius = 110.0;
      
      return AnimatedBuilder(
        animation: _expandAnimation,
        builder: (context, child) {
          final currentRadius = radius * _expandAnimation.value;
          final x = cos(radians) * currentRadius;
          final y = sin(radians) * currentRadius;
          
          return Transform.translate(
            offset: Offset(x, y),
            child: Opacity(
              opacity: _expandAnimation.value,
              child: Transform.scale(
                scale: 0.5 + (_expandAnimation.value * 0.5),
                child: child,
              ),
            ),
          );
        },
        child: _buildRadialButton(option),
      );
    }).toList();
  }

  Widget _buildRadialButton(_RadialOption option) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _toggleExpanded();
        option.onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  option.color,
                  option.color.withValues(alpha: 0.7),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: option.color.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              option.icon,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            option.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterButton() {
    return GestureDetector(
      onTap: _toggleExpanded,
      child: AnimatedBuilder(
        animation: _expandAnimation,
        builder: (context, child) {
          return Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isExpanded
                    ? [
                        const Color(0xFF2D2D4A),
                        const Color(0xFF1A1A2E),
                      ]
                    : [
                        const Color(0xFF00D9FF),
                        const Color(0xFF7C4DFF),
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: (_isExpanded
                          ? Colors.white
                          : const Color(0xFF00D9FF))
                      .withValues(alpha: 0.3),
                  blurRadius: 40,
                  spreadRadius: _isExpanded ? 0 : 10,
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _isExpanded
                  ? const Icon(
                      Icons.close,
                      key: ValueKey('close'),
                      size: 48,
                      color: Colors.white,
                    )
                  : Column(
                      key: const ValueKey('report'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add,
                          size: 48,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Report',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  void _toggleExpanded() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            GestureDetector(
              onTap: _navigateToFeed,
              child: Text(
                'See all',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF00D9FF),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _recentReports.length,
            itemBuilder: (context, index) {
              return _buildRecentItem(_recentReports[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecentItem(HazardReport report) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Container(
                color: const Color(0xFF252542),
                child: Center(
                  child: Icon(
                    Icons.image_outlined,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.transcript.isNotEmpty 
                      ? report.transcript 
                      : 'Hazard reported',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(report.status),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    report.status.displayName,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ReportStatus status) {
    switch (status) {
      case ReportStatus.pending:
        return const Color(0xFF3D3D5C);
      case ReportStatus.acknowledged:
        return const Color(0xFF1E3A5F);
      case ReportStatus.inProgress:
        return const Color(0xFF5C3D1E);
      case ReportStatus.fixed:
        return const Color(0xFF1E5C3D);
    }
  }

  void _startCameraReporting() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CameraScreen(),
      ),
    ).then((_) => _loadRecentReports());
  }

  void _startVoiceReporting() {
    // Navigate to a standalone voice recording screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const VoiceOnlyScreen(),
      ),
    ).then((_) => _loadRecentReports());
  }

  void _startTextReporting() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TextReportScreen(),
      ),
    ).then((_) => _loadRecentReports());
  }

  void _navigateToFeed() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const FeedScreen(),
      ),
    ).then((_) => _loadRecentReports());
  }

  Future<void> _handleLogout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }
}

/// Helper class for radial menu options
class _RadialOption {
  final IconData icon;
  final String label;
  final double angle;
  final Color color;
  final VoidCallback onTap;

  const _RadialOption({
    required this.icon,
    required this.label,
    required this.angle,
    required this.color,
    required this.onTap,
  });
}

