import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PausedOverlay extends StatelessWidget {
  final VoidCallback onResumePressed;

  const PausedOverlay({super.key, required this.onResumePressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Paused',
            style: TextStyle(fontSize: 48, color: Color(0xFFFF4500)), // DOOM fire orange
          ).animate().fade(duration: 600.ms).scale(duration: 600.ms),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onResumePressed,
            child: const Text('Resume'),
          ).animate().fade(duration: 600.ms).slideY(begin: 0.5, end: 0),
        ],
      ),
    );
  }
}