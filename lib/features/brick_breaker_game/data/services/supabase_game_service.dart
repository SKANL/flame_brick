// supabase_game_service.dart
// This file provides a service for storing and retrieving game data using Supabase.

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseGameService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Saves a game result to the 'game_results' table.
  Future<void> saveGameResult({
    required String userId,
    required int score,
    required int level,
    required bool won,
  }) async {
    await _supabase.from('game_results').insert({
      'user_id': userId,
      'score': score,
      'level': level,
      'won': won,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Retrieves the game history for a specific user.
  Future<List<Map<String, dynamic>>> getGameHistory(String userId) async {
    final response = await _supabase
        .from('game_results')
        .select('score, level, won, created_at')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return response;
  }

  // Retrieves the global leaderboard (top 10 scores).
  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final response = await _supabase
        .from('game_results')
        .select('score, profiles(username)') // Assuming a profiles table with username.
        .order('score', ascending: false)
        .limit(10);
    return response;
  }

  // Retrieves the maximum score for a specific user.
  Future<int> getMaxScore(String userId) async {
    final response = await _supabase
        .from('game_results')
        .select('score')
        .eq('user_id', userId)
        .order('score', ascending: false)
        .limit(1);
    if (response.isNotEmpty) {
      return response.first['score'] as int;
    } else {
      return 0;
    }
  }
}