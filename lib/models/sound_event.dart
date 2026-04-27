import 'package:flutter/material.dart';

enum SoundPriority { low, medium, high, critical }

enum HapticPattern { singleTap, doubleTap, rapidPulse, continuousWave, longBurst }

class SoundProfile {
  final String label;
  final String displayName;
  final SoundPriority priority;
  final Color primaryColor;
  final Color secondaryColor;
  final VisualStyle visualStyle;
  final HapticPattern hapticPattern;
  final String emoji;

  const SoundProfile({
    required this.label,
    required this.displayName,
    required this.priority,
    required this.primaryColor,
    required this.secondaryColor,
    required this.visualStyle,
    required this.hapticPattern,
    required this.emoji,
  });
}

enum VisualStyle {
  sharpPulse,    // Siren, alarm → angular red spikes
  ripple,        // Rain, water → circular blue waves
  fracture,      // Glass break → explosive fractal shards
  softWave,      // Baby cry → gentle rhythmic curves
  radialBurst,   // Clap, knock → expanding rings
  steadyGlow,    // Speech, music → smooth undulating form
  chaosSpike,    // Thunder → chaotic jagged noise
}

class SoundEvent {
  final SoundProfile profile;
  final double confidence;   // 0.0–1.0
  final double amplitude;    // normalized 0.0–1.0
  final DateTime timestamp;

  const SoundEvent({
    required this.profile,
    required this.confidence,
    required this.amplitude,
    required this.timestamp,
  });

  String get name => profile.displayName;
  String get priorityLabel => profile.priority.name[0].toUpperCase() + profile.priority.name.substring(1);
}

class SoundRegistry {
  static const Map<String, SoundProfile> _profiles = {
    'Siren': SoundProfile(
      label: 'Siren',
      displayName: 'Siren',
      priority: SoundPriority.critical,
      primaryColor: Color(0xFFFF2D2D),
      secondaryColor: Color(0xFFFF8C00),
      visualStyle: VisualStyle.sharpPulse,
      hapticPattern: HapticPattern.rapidPulse,
      emoji: '🚨',
    ),
    'Music': SoundProfile(
      label: 'Music',
      displayName: 'Music',
      priority: SoundPriority.low,
      primaryColor: Color(0xFFAB47BC),
      secondaryColor: Color(0xFF7B1FA2),
      visualStyle: VisualStyle.steadyGlow,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '🎵',
    ),
    'Speech': SoundProfile(
      label: 'Speech',
      displayName: 'Speech',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFF26C6DA),
      secondaryColor: Color(0xFF00838F),
      visualStyle: VisualStyle.steadyGlow,
      hapticPattern: HapticPattern.singleTap,
      emoji: '🗣️',
    ),

    'Rain': SoundProfile(
      label: 'Rain',
      displayName: 'Rain',
      priority: SoundPriority.low,
      primaryColor: Color(0xFF4FC3F7),
      secondaryColor: Color(0xFF0288D1),
      visualStyle: VisualStyle.ripple,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '🌧️',
    ),
    'Raindrop': SoundProfile(
      label: 'Raindrop',
      displayName: 'Rain',
      priority: SoundPriority.low,
      primaryColor: Color(0xFF4FC3F7),
      secondaryColor: Color(0xFF0288D1),
      visualStyle: VisualStyle.ripple,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '🌧️',
    ),
    'Rain on surface': SoundProfile(
      label: 'Rain on surface',
      displayName: 'Rain',
      priority: SoundPriority.low,
      primaryColor: Color(0xFF4FC3F7),
      secondaryColor: Color(0xFF0288D1),
      visualStyle: VisualStyle.ripple,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '🌧️',
    ),
    'Knock': SoundProfile(
      label: 'Knock',
      displayName: 'Knock',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFA5D6A7),
      secondaryColor: Color(0xFF388E3C),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🚪',
    ),
    'Tap': SoundProfile(
      label: 'Tap',
      displayName: 'Knock',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFA5D6A7),
      secondaryColor: Color(0xFF388E3C),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🚪',
    ),
    'Knocking': SoundProfile(
      label: 'Knocking',
      displayName: 'Knocking',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFA5D6A7),
      secondaryColor: Color(0xFF388E3C),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🚪',
    ),
    'Tapping': SoundProfile(
      label: 'Tapping',
      displayName: 'Tapping',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFA5D6A7),
      secondaryColor: Color(0xFF388E3C),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🚪',
    ),

    'Clapping': SoundProfile(
      label: 'Clapping',
      displayName: 'Clapping',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFFFB300),
      secondaryColor: Color(0xFFFF6F00),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '👏',
    ),
    'Clap': SoundProfile(
      label: 'Clap',
      displayName: 'Clapping',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFFFB300),
      secondaryColor: Color(0xFFFF6F00),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '👏',
    ),
    'Hands': SoundProfile(
      label: 'Hands',
      displayName: 'Clapping',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFFFB300),
      secondaryColor: Color(0xFFFF6F00),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '👏',
    ),
    'Baby cry, infant cry': SoundProfile(
      label: 'Baby cry, infant cry',
      displayName: 'Baby Crying',
      priority: SoundPriority.high,
      primaryColor: Color(0xFFFFE066),
      secondaryColor: Color(0xFFFFB347),
      visualStyle: VisualStyle.softWave,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '👶',
    ),
    'Baby crying': SoundProfile(
      label: 'Baby crying',
      displayName: 'Baby Crying',
      priority: SoundPriority.high,
      primaryColor: Color(0xFFFFE066),
      secondaryColor: Color(0xFFFFB347),
      visualStyle: VisualStyle.softWave,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '👶',
    ),
    'Crying, sobbing': SoundProfile(
      label: 'Crying, sobbing',
      displayName: 'Baby Crying',
      priority: SoundPriority.high,
      primaryColor: Color(0xFFFFE066),
      secondaryColor: Color(0xFFFFB347),
      visualStyle: VisualStyle.softWave,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '👶',
    ),
    'Whimper': SoundProfile(
      label: 'Whimper',
      displayName: 'Baby Crying',
      priority: SoundPriority.high,
      primaryColor: Color(0xFFFFE066),
      secondaryColor: Color(0xFFFFB347),
      visualStyle: VisualStyle.softWave,
      hapticPattern: HapticPattern.continuousWave,
      emoji: '👶',
    ),
    'Car horn, auto horn': SoundProfile(
      label: 'Car horn, auto horn',
      displayName: 'Car Horn',
      priority: SoundPriority.high,
      primaryColor: Color(0xFFFF6B35),
      secondaryColor: Color(0xFFFFD700),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🚗',
    ),
    'Car horn': SoundProfile(
      label: 'Car horn',
      displayName: 'Car Horn',
      priority: SoundPriority.high,
      primaryColor: Color(0xFFFF6B35),
      secondaryColor: Color(0xFFFFD700),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🚗',
    ),
    'Glass': SoundProfile(
      label: 'Glass',
      displayName: 'Glass Breaking',
      priority: SoundPriority.critical,
      primaryColor: Color(0xFFE0E0E0),
      secondaryColor: Color(0xFF90CAF9),
      visualStyle: VisualStyle.fracture,
      hapticPattern: HapticPattern.longBurst,
      emoji: '💥',
    ),
    'Breaking': SoundProfile(
      label: 'Breaking',
      displayName: 'Glass Breaking',
      priority: SoundPriority.critical,
      primaryColor: Color(0xFFE0E0E0),
      secondaryColor: Color(0xFF90CAF9),
      visualStyle: VisualStyle.fracture,
      hapticPattern: HapticPattern.longBurst,
      emoji: '💥',
    ),
    'Thunder': SoundProfile(
      label: 'Thunder',
      displayName: 'Thunder',
      priority: SoundPriority.high,
      primaryColor: Color(0xFF7E57C2),
      secondaryColor: Color(0xFFFFEB3B),
      visualStyle: VisualStyle.chaosSpike,
      hapticPattern: HapticPattern.longBurst,
      emoji: '⚡',
    ),
    'Thunderstorm': SoundProfile(
      label: 'Thunderstorm',
      displayName: 'Thunder',
      priority: SoundPriority.high,
      primaryColor: Color(0xFF7E57C2),
      secondaryColor: Color(0xFFFFEB3B),
      visualStyle: VisualStyle.chaosSpike,
      hapticPattern: HapticPattern.longBurst,
      emoji: '⚡',
    ),
    'Alarm': SoundProfile(
      label: 'Alarm',
      displayName: 'Alarm',
      priority: SoundPriority.critical,
      primaryColor: Color(0xFFFF1744),
      secondaryColor: Color(0xFFFF6D00),
      visualStyle: VisualStyle.sharpPulse,
      hapticPattern: HapticPattern.rapidPulse,
      emoji: '🔔',
    ),
    'Fire alarm': SoundProfile(
      label: 'Fire alarm',
      displayName: 'Fire Alarm',
      priority: SoundPriority.critical,
      primaryColor: Color(0xFFFF1744),
      secondaryColor: Color(0xFFFF6D00),
      visualStyle: VisualStyle.sharpPulse,
      hapticPattern: HapticPattern.rapidPulse,
      emoji: '🔥',
    ),
    'Smoke detector': SoundProfile(
      label: 'Smoke detector',
      displayName: 'Smoke Alarm',
      priority: SoundPriority.critical,
      primaryColor: Color(0xFFFF1744),
      secondaryColor: Color(0xFFFF6D00),
      visualStyle: VisualStyle.sharpPulse,
      hapticPattern: HapticPattern.rapidPulse,
      emoji: '🔥',
    ),
    'Dog': SoundProfile(
      label: 'Dog',
      displayName: 'Dog Barking',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFFF8C42),
      secondaryColor: Color(0xFFFFD700),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🐕',
    ),
    'Dog barking': SoundProfile(
      label: 'Dog barking',
      displayName: 'Dog Barking',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFFF8C42),
      secondaryColor: Color(0xFFFFD700),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🐕',
    ),
    'Bark': SoundProfile(
      label: 'Bark',
      displayName: 'Dog Barking',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFFFF8C42),
      secondaryColor: Color(0xFFFFD700),
      visualStyle: VisualStyle.radialBurst,
      hapticPattern: HapticPattern.doubleTap,
      emoji: '🐕',
    ),

    'Animal': SoundProfile(
      label: 'Animal', displayName: 'Animal Sound',
      priority: SoundPriority.medium,
      primaryColor: Color(0xFF8D6E63), secondaryColor: Color(0xFFFFB300),
      visualStyle: VisualStyle.radialBurst, hapticPattern: HapticPattern.doubleTap, emoji: '🐾',
    ),

    'unknown': SoundProfile(
      label: 'unknown',
      displayName: 'Unknown Sound',
      priority: SoundPriority.low,
      primaryColor: Color(0xFF78909C),
      secondaryColor: Color(0xFF546E7A),
      visualStyle: VisualStyle.steadyGlow,
      hapticPattern: HapticPattern.singleTap,
      emoji: '❓',
    ),

    'Water': SoundProfile(
      label: 'Water', displayName: 'Rain / Water',
      priority: SoundPriority.low,
      primaryColor: Color(0xFF4FC3F7), secondaryColor: Color(0xFF0288D1),
      visualStyle: VisualStyle.ripple, hapticPattern: HapticPattern.continuousWave, emoji: '🌧️',
    ),
    'Splash, splatter': SoundProfile(
      label: 'Splash, splatter', displayName: 'Splash',
      priority: SoundPriority.low,
      primaryColor: Color(0xFF4FC3F7), secondaryColor: Color(0xFF0288D1),
      visualStyle: VisualStyle.ripple, hapticPattern: HapticPattern.continuousWave, emoji: '💧',
    ),
    'Splash': SoundProfile(
      label: 'Splash', displayName: 'Splash',
      priority: SoundPriority.low,
      primaryColor: Color(0xFF4FC3F7), secondaryColor: Color(0xFF0288D1),
      visualStyle: VisualStyle.ripple, hapticPattern: HapticPattern.continuousWave, emoji: '💧',
    ),
  };

  static SoundProfile resolve(String label) {
    if (_profiles.containsKey(label)) return _profiles[label]!;
    for (final key in _profiles.keys) {
      if (key == 'unknown') continue;
      if (label.toLowerCase().contains(key.toLowerCase()) ||
          key.toLowerCase().contains(label.toLowerCase())) {
        return _profiles[key]!;
      }
    }
    return _profiles['unknown']!;
  }
}
