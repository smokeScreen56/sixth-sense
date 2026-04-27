import 'dart:async';
import 'package:flutter/material.dart';
import '../models/sound_event.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../widgets/sound_visualizer.dart';
import '../widgets/sound_history_tile.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String feedbackMode;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.feedbackMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioService _audio = AudioService();
  final HapticService _haptic = HapticService();

  SoundEvent? _currentEvent;
  final List<SoundEvent> _history = [];
  StreamSubscription<SoundEvent>? _subscription;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _haptic.setEnabled(
      widget.feedbackMode == 'Vibration' || widget.feedbackMode == 'Both',
    );
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _audio.stop();
      _subscription?.cancel();
      setState(() {
        _isListening = false;
        _currentEvent = null;
      });
    } else {
      await _audio.start();
      _subscription = _audio.soundEvents.listen(_onSoundEvent);
      setState(() => _isListening = true);
    }
  }

  void _onSoundEvent(SoundEvent event) {
    setState(() {
      _currentEvent = event;
      _history.insert(0, event);
      if (_history.length > 30) _history.removeLast();
    });
    _haptic.play(event);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildVisualizerSection(),
            _buildListenButton(),
            _buildHistorySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sixth Sense',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Hi, ${widget.userName}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _modeIcon(widget.feedbackMode),
                  size: 13,
                  color: Colors.white38,
                ),
                const SizedBox(width: 5),
                Text(
                  widget.feedbackMode,
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildVisualizerSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SizedBox(
        height: 220,
        child: SoundVisualizer(
          currentEvent: _currentEvent,
          isListening: _isListening,
        ),
      ),
    );
  }


  Widget _buildListenButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: TextButton(
          onPressed: _toggleListening,
          style: TextButton.styleFrom(
            backgroundColor: _isListening
                ? const Color(0xFFFF416C).withValues(alpha: 0.85)
                : const Color(0xFF8E54E9).withValues(alpha: 0.85),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isListening ? Icons.stop_rounded : Icons.hearing,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _isListening ? 'Stop Listening' : 'Start Listening',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildHistorySection() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Recent Sounds',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (_history.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => _history.clear()),
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _history.isEmpty
                  ? Center(
                      child: Text(
                        _isListening
                            ? 'Waiting for sounds...'
                            : 'Start listening to detect sounds',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.25),
                          fontSize: 13,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) => SoundHistoryTile(
                        event: _history[index],
                        isLatest: index == 0,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _modeIcon(String mode) => switch (mode) {
        'Visual'    => Icons.visibility,
        'Vibration' => Icons.vibration,
        _           => Icons.sensors,
      };
}
