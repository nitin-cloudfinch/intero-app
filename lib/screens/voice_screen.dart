import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../widgets/waveform_painter.dart';
import 'review_screen.dart';

/// Voice capture screen with hold-to-speak functionality
class VoiceScreen extends StatefulWidget {
  final String imagePath;

  const VoiceScreen({super.key, required this.imagePath});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> with SingleTickerProviderStateMixin {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _hasPermission = false;
  Timer? _recordingTimer;
  int _recordingSeconds = 0;
  static const int _maxRecordingSeconds = 10;
  
  // For waveform animation
  List<double> _amplitudes = List.filled(50, 0.0);
  Timer? _amplitudeTimer;
  
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _checkPermission();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  Future<void> _checkPermission() async {
    final status = await Permission.microphone.request();
    setState(() {
      _hasPermission = status.isGranted;
    });
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _amplitudeTimer?.cancel();
    _audioRecorder.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            _buildTopBar(),
            
            // Image preview
            Expanded(
              flex: 2,
              child: _buildImagePreview(),
            ),
            
            // Voice capture section
            Expanded(
              flex: 3,
              child: _buildVoiceCapture(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _skipVoice,
            child: Text(
              'Skip',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          File(widget.imagePath),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildVoiceCapture() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Instructions
        Text(
          _isRecording ? 'Listening...' : 'Describe the hazard',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        if (!_isRecording)
          Text(
            'Hold the button to speak',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        
        const SizedBox(height: 24),
        
        // Waveform or timer
        SizedBox(
          height: 80,
          child: _isRecording
              ? _buildWaveform()
              : _buildIdleWaveform(),
        ),
        
        // Timer
        if (_isRecording) ...[
          const SizedBox(height: 16),
          Text(
            '$_recordingSeconds / $_maxRecordingSeconds s',
            style: TextStyle(
              fontSize: 16,
              color: const Color(0xFF00D9FF),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        
        const SizedBox(height: 32),
        
        // Mic button
        _buildMicButton(),
        
        const SizedBox(height: 48),
      ],
    );
  }

  Widget _buildWaveform() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: CustomPaint(
        painter: WaveformPainter(
          amplitudes: _amplitudes,
          color: const Color(0xFF00D9FF),
        ),
        size: const Size(double.infinity, 80),
      ),
    );
  }

  Widget _buildIdleWaveform() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final idleAmplitudes = List.generate(50, (i) {
          return 0.1 + 0.05 * sin(_pulseController.value * pi * 2 + i * 0.2);
        });
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: CustomPaint(
            painter: WaveformPainter(
              amplitudes: idleAmplitudes,
              color: Colors.white.withValues(alpha: 0.3),
            ),
            size: const Size(double.infinity, 80),
          ),
        );
      },
    );
  }

  Widget _buildMicButton() {
    return GestureDetector(
      onTapDown: (_) => _startRecording(),
      onTapUp: (_) => _stopRecording(),
      onTapCancel: () => _stopRecording(),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _isRecording
                  ? const LinearGradient(
                      colors: [Color(0xFFFF5252), Color(0xFFFF1744)],
                    )
                  : LinearGradient(
                      colors: [
                        const Color(0xFF00D9FF),
                        const Color(0xFF7C4DFF),
                      ],
                    ),
              boxShadow: [
                BoxShadow(
                  color: (_isRecording
                          ? const Color(0xFFFF5252)
                          : const Color(0xFF00D9FF))
                      .withValues(alpha: 0.4 + _pulseController.value * 0.2),
                  blurRadius: 30 + _pulseController.value * 10,
                  spreadRadius: _pulseController.value * 5,
                ),
              ],
            ),
            child: Icon(
              _isRecording ? Icons.mic : Icons.mic_none,
              size: 48,
              color: Colors.white,
            ),
          );
        },
      ),
    );
  }

  Future<void> _startRecording() async {
    if (!_hasPermission) {
      await _checkPermission();
      if (!_hasPermission) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission required'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    HapticFeedback.mediumImpact();

    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '${directory.path}/voice_$timestamp.m4a';

    try {
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );

      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
      });

      // Timer for max duration
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _recordingSeconds++;
        });
        if (_recordingSeconds >= _maxRecordingSeconds) {
          _stopRecording();
        }
      });

      // Amplitude timer for waveform
      _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 50), (_) async {
        if (_isRecording) {
          final amplitude = await _audioRecorder.getAmplitude();
          final normalized = ((amplitude.current + 60) / 60).clamp(0.0, 1.0);
          setState(() {
            _amplitudes = [..._amplitudes.sublist(1), normalized];
          });
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to start recording: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording) return;

    _recordingTimer?.cancel();
    _amplitudeTimer?.cancel();

    HapticFeedback.mediumImpact();

    try {
      final path = await _audioRecorder.stop();
      
      setState(() {
        _isRecording = false;
        _amplitudes = List.filled(50, 0.0);
      });

      if (path != null && mounted) {
        // Mock transcription - in production this would call a speech-to-text API
        final mockTranscript = _generateMockTranscript();
        
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ReviewScreen(
              imagePath: widget.imagePath,
              audioPath: path,
              transcript: mockTranscript,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
    }
  }

  void _skipVoice() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ReviewScreen(
          imagePath: widget.imagePath,
          audioPath: null,
          transcript: '',
        ),
      ),
    );
  }

  String _generateMockTranscript() {
    // Mock transcriptions for demo purposes
    final transcripts = [
      'Wet floor near the entrance, potential slip hazard',
      'Broken guardrail on the stairway',
      'Exposed wiring in the maintenance room',
      'Oil spill in the loading dock area',
      'Missing safety sign at the construction zone',
      'Cracked floor tiles creating trip hazard',
    ];
    return transcripts[DateTime.now().millisecond % transcripts.length];
  }
}
