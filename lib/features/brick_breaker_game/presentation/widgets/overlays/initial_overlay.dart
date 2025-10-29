import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/pages/leaderboard_screen.dart';

class InitialOverlay extends StatelessWidget {
  final VoidCallback onPlayPressed;
  final VoidCallback onLogoutPressed;

  const InitialOverlay({super.key, required this.onPlayPressed, required this.onLogoutPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Brick Breaker',
            style: TextStyle(fontSize: 48, color: Color(0xFFFF4500)), // DOOM fire orange
          ).animate().fade(duration: 1000.ms).slideY(begin: -0.5, end: 0),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onPlayPressed,
            child: const Text('Play'),
          ).animate(delay: 300.ms).fade(duration: 800.ms).slideY(begin: 0.5, end: 0),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const LeaderboardScreen()),
              );
            },
            child: const Text('Leaderboard'),
          ).animate(delay: 500.ms).fade(duration: 800.ms).slideY(begin: 0.5, end: 0),
          const SizedBox(height: 10),
          const Text(
            'Instructions: Move paddle with arrow keys or drag. Break all bricks!',
            style: TextStyle(fontSize: 16, color: Color(0xFFFF6600)), // Infernal orange
            textAlign: TextAlign.center,
          ).animate(delay: 700.ms).fade(duration: 800.ms).slideY(begin: 0.5, end: 0),
          const SizedBox(height: 30),
          TextButton(
            onPressed: onLogoutPressed,
            child: const Text(
              'Logout',
              style: TextStyle(color: Color(0xFF8B0000)), // Blood red
            ),
          ).animate(delay: 900.ms).fade(duration: 800.ms),
        ],
      ),
    );
  }
}