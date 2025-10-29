import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GameOverOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onRestartPressed;

  const GameOverOverlay({super.key, required this.score, required this.onRestartPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Game Over',
            style: TextStyle(fontSize: 48, color: Color(0xFF8B0000)), // Blood red for game over
          ).animate().fade(duration: 600.ms).scale(duration: 600.ms),
          const SizedBox(height: 10),
          Text(
            'Your Score: $score',
            style: const TextStyle(fontSize: 24, color: Color(0xFFFF6600)), // Infernal orange
          ).animate(delay: 300.ms).fade(duration: 600.ms).slideY(begin: 0.5, end: 0),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onRestartPressed,
            child: const Text('Restart'),
          ).animate().fade(duration: 600.ms).slideY(begin: 0.5, end: 0),
        ],
      ),
    );
  }
}