import 'package:flutter/material.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/data/services/supabase_game_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final SupabaseGameService _gameService = SupabaseGameService();
  late Future<List<Map<String, dynamic>>> _leaderboardFuture;

  @override
  void initState() {
    super.initState();
    _leaderboardFuture = _gameService.getLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        backgroundColor: const Color(0xFF1C0A00), // Dark brown (DOOM hell)
        elevation: 0,
      ),
      backgroundColor: const Color(0xFF0D0208), // Deep black (DOOM background)
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _leaderboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Color(0xFF8B0000)))); // Blood red for errors
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No scores yet. Be the first!'));
          }

          final scores = snapshot.data!;

          return ListView.builder(
            itemCount: scores.length,
            itemBuilder: (context, index) {
              final scoreData = scores[index];
              final username = scoreData['profiles']?['username'] ?? 'Anonymous';
              final score = scoreData['score'];
              final rank = index + 1;

              return ListTile(
                leading: Text(
                  '$rank.',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFFAA00)), // Bright orange (DOOM bonus)
                ),
                title: Text(username, style: const TextStyle(fontSize: 18, color: Color(0xFFFF6600))), // Infernal orange
                trailing: Text(score.toString(), style: const TextStyle(fontSize: 20, color: Color(0xFF39FF14))), // Toxic green
              );
            },
          );
        },
      ),
    );
  }
}