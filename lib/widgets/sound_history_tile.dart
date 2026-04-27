import 'package:flutter/material.dart';
import '../models/sound_event.dart';

class SoundHistoryTile extends StatelessWidget {
  final SoundEvent event;
  final bool isLatest;

  const SoundHistoryTile({
    super.key,
    required this.event,
    this.isLatest = false,
  });

  @override
  Widget build(BuildContext context) {
    final timeLabel = _formatTime(event.timestamp);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: isLatest
            ? event.profile.primaryColor.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isLatest
              ? event.profile.primaryColor.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Text(
          event.profile.emoji,
          style: const TextStyle(fontSize: 22),
        ),
        title: Text(
          event.profile.displayName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          '${(event.confidence * 100).toInt()}% · ${event.priorityLabel}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 11,
          ),
        ),
        trailing: Text(
          timeLabel,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
