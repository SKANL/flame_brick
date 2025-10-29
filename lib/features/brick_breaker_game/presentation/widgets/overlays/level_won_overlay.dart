import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class LevelWonOverlay extends StatelessWidget {
  final VoidCallback onNextLevelPressed;

  const LevelWonOverlay({super.key, required this.onNextLevelPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Level Won!',
            style: TextStyle(fontSize: 48, color: Color(0xFF39FF14)), // Toxic green for victory
          ).animate().fade(duration: 600.ms).scale(duration: 600.ms),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onNextLevelPressed,
            child: const Text('Next Level'),
          ).animate().fade(duration: 600.ms).slideY(begin: 0.5, end: 0),
        ],
      ),
    );
  }
}