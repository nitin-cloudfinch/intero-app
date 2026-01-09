import 'dart:math';
import 'package:flutter/material.dart';

/// Custom painter for audio waveform visualization
class WaveformPainter extends CustomPainter {
  final List<double> amplitudes;
  final Color color;
  final double progress;

  WaveformPainter({
    required this.amplitudes,
    required this.color,
    this.progress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (amplitudes.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final barWidth = 4.0;
    final barSpacing = 3.0;
    final totalWidth = barWidth + barSpacing;
    final barCount = (size.width / totalWidth).floor();
    
    final centerY = size.height / 2;
    final maxAmplitude = size.height / 2 - 4;

    for (int i = 0; i < barCount; i++) {
      final amplitudeIndex = (i * amplitudes.length / barCount).floor();
      final amplitude = amplitudes.isNotEmpty && amplitudeIndex < amplitudes.length
          ? amplitudes[amplitudeIndex]
          : 0.0;
      
      // Apply some visual smoothing
      final smoothedAmplitude = amplitude * 0.8 + 0.2;
      final barHeight = max(4.0, smoothedAmplitude * maxAmplitude * 2);
      
      final x = i * totalWidth + barWidth / 2;
      final top = centerY - barHeight / 2;
      final bottom = centerY + barHeight / 2;

      // Fade based on progress
      final opacity = i < barCount * progress ? 1.0 : 0.3;
      paint.color = color.withValues(alpha: opacity);

      canvas.drawLine(
        Offset(x, top),
        Offset(x, bottom),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WaveformPainter oldDelegate) {
    return oldDelegate.amplitudes != amplitudes ||
        oldDelegate.progress != progress;
  }
}

/// Animated waveform widget that shows audio levels
class WaveformDisplay extends StatefulWidget {
  final bool isRecording;
  final Stream<double>? amplitudeStream;
  final Color color;

  const WaveformDisplay({
    super.key,
    required this.isRecording,
    this.amplitudeStream,
    this.color = const Color(0xFF00D9FF),
  });

  @override
  State<WaveformDisplay> createState() => _WaveformDisplayState();
}

class _WaveformDisplayState extends State<WaveformDisplay>
    with SingleTickerProviderStateMixin {
  final List<double> _amplitudes = List.filled(50, 0.0);
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..repeat();

    widget.amplitudeStream?.listen((amplitude) {
      if (mounted && widget.isRecording) {
        setState(() {
          _amplitudes.removeAt(0);
          _amplitudes.add(amplitude.clamp(0.0, 1.0));
        });
      }
    });
  }

  @override
  void didUpdateWidget(WaveformDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isRecording && oldWidget.isRecording) {
      // Reset when recording stops
      _amplitudes.fillRange(0, _amplitudes.length, 0.0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return CustomPaint(
          painter: WaveformPainter(
            amplitudes: widget.isRecording ? _amplitudes : _generateIdleWave(),
            color: widget.color,
          ),
          size: const Size(double.infinity, 80),
        );
      },
    );
  }

  List<double> _generateIdleWave() {
    // Generate subtle idle animation
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
    return List.generate(50, (i) {
      return 0.1 + 0.05 * sin(time * 2 + i * 0.2);
    });
  }
}
