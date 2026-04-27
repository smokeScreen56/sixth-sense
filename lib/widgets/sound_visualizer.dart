import 'package:flutter/material.dart';
import '../models/sound_event.dart';
import '../painters/sound_painter.dart';

class SoundVisualizer extends StatefulWidget {
  final SoundEvent? currentEvent;
  final bool isListening;

  const SoundVisualizer({
    super.key,
    required this.currentEvent,
    required this.isListening,
  });

  @override
  State<SoundVisualizer> createState() => _SoundVisualizerState();
}

class _SoundVisualizerState extends State<SoundVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _amplitude = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void didUpdateWidget(SoundVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.currentEvent != null &&
        widget.currentEvent != oldWidget.currentEvent) {
      _amplitude = widget.currentEvent!.amplitude;
    }
    
    if (widget.currentEvent != null) {
      final priority = widget.currentEvent!.profile.priority;
      _controller.duration = switch (priority) {
        SoundPriority.critical => const Duration(milliseconds: 800),
        SoundPriority.high     => const Duration(milliseconds: 1500),
        SoundPriority.medium   => const Duration(seconds: 2),
        SoundPriority.low      => const Duration(seconds: 4),
      };
    } else {
      _controller.duration = const Duration(seconds: 4);
      _amplitude = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.black,
        boxShadow: widget.currentEvent != null
            ? [
                BoxShadow(
                  color: widget.currentEvent!.profile.primaryColor.withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ]
            : [],
      ),
      clipBehavior: Clip.hardEdge,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: SoundPainter(
              currentEvent: widget.isListening ? widget.currentEvent : null,
              phase: _controller.value,
              amplitude: _amplitude,
            ),
            child: _buildOverlay(),
          );
        },
      ),
    );
  }

  Widget _buildOverlay() {
    if (!widget.isListening) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hearing_disabled, size: 40, color: Colors.white24),
            SizedBox(height: 8),
            Text('Tap to activate', style: TextStyle(color: Colors.white38, fontSize: 13)),
          ],
        ),
      );
    }

    if (widget.currentEvent == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hearing, size: 40, color: Colors.white38),
            SizedBox(height: 8),
            Text('Listening...', style: TextStyle(color: Colors.white54, fontSize: 13)),
          ],
        ),
      );
    }

    final event = widget.currentEvent!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(event.profile.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.profile.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      '${(event.confidence * 100).toInt()}% confidence',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _PriorityChip(priority: event.profile.priority),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final SoundPriority priority;

  const _PriorityChip({required this.priority});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (priority) {
      SoundPriority.critical => ('CRITICAL', Colors.red),
      SoundPriority.high     => ('HIGH', Colors.orange),
      SoundPriority.medium   => ('MED', Colors.yellow.shade700),
      SoundPriority.low      => ('LOW', Colors.green),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
