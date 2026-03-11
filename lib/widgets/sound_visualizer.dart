import 'package:flutter/material.dart';

class SoundVisualizer extends StatelessWidget {
  final bool isListening;

  const SoundVisualizer({super.key, required this.isListening});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isListening ? Colors.green.shade100 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Icon(
          isListening ? Icons.graphic_eq : Icons.hearing_disabled,
          size: 60,
          color: isListening ? Colors.green : Colors.grey,
        ),
      ),
    );
  }
}