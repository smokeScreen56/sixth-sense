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

  List<Map<String, String>> soundHistory = [
    {"name": "Siren", "priority": "High"},
    {"name": "Baby Cry", "priority": "Medium"},
    {"name": "Car Horn", "priority": "Low"},
  ];

  bool isListening = false;

  void toggleListening() {
    setState(() {
      isListening = !isListening;

      if (isListening) {
        soundHistory.insert(0, {
          "name": "Random Sound",
          "priority": "Low"
        });
      }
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

            const SizedBox(height: 20),

            const Text(
              "Recent Sounds",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: soundHistory.length,
                itemBuilder: (context, index) {
                  final sound = soundHistory[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.volume_up),
                      title: Text(sound["name"]!),
                      subtitle: Text("Priority: ${sound["priority"]}"),
                    ),
                  );
                },
              ),
            ),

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