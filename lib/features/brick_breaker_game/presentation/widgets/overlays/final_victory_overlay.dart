import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FinalVictoryOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onRestartPressed;

  const FinalVictoryOverlay({super.key, required this.score, required this.onRestartPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'You Won!',
            style: TextStyle(fontSize: 48, color: Color(0xFF39FF14)), // Toxic green for ultimate victory
          ).animate().fade(duration: 600.ms).scale(duration: 600.ms),
          const SizedBox(height: 10),
          const Text(
            '¡Eres una leyenda rompiendo ladrillos!',
            style: TextStyle(fontSize: 18, color: Color(0xFFFF6600)), // Infernal orange
            textAlign: TextAlign.center,
          )
              .animate(delay: 300.ms)
              .fade(duration: 600.ms)
              .slideY(begin: 0.5, end: 0),
          const SizedBox(height: 10),
          Text(
            'Final Score: $score',
            style: const TextStyle(fontSize: 24, color: Color(0xFFFFAA00)), // Bright orange
          ).animate(delay: 500.ms).fade(duration: 600.ms).slideY(begin: 0.5, end: 0),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onRestartPressed,
            child: const Text('Play Again'),
          ).animate().fade(duration: 600.ms).slideY(begin: 0.5, end: 0),
        ],
      ),
    );
  }
}