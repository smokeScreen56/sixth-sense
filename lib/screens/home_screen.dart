import 'package:flutter/material.dart';
import '../widgets/sound_visualizer.dart';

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
  bool isListening = false;

  void toggleListening() {
    setState(() {
      isListening = !isListening;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sixth Sense"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome, ${widget.userName}",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text("Feedback Mode: ${widget.feedbackMode}"),

            const SizedBox(height: 30),

            Text(
              isListening
                  ? "Listening for sounds..."
                  : "Tap to start listening",
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 30),

            SoundVisualizer(isListening: isListening),

            const Spacer(),

            Center(
              child: ElevatedButton(
                onPressed: toggleListening,
                child: Text(
                  isListening ? "Stop Listening" : "Start Listening",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}