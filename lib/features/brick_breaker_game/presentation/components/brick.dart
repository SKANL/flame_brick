// brick.dart
// This file defines the Brick component for the Brick Breaker game.

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/power_up.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/domain/enums/power_up_type.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/pages/brick_breaker_game_page.dart';

class Brick extends RectangleComponent with CollisionCallbacks {
  final Color color;
  final BrickBreakerGamePage game;

  Brick({required super.position, required super.size, required this.color, required this.game})
      : super(anchor: Anchor.center) {
    paint = Paint()..color = color;
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(RectangleHitbox()); // Add a hitbox for collision detection.
  }

  @override
  void onRemove() {
    super.onRemove();
  game.audioService.playSFX('audio_v2/brick_hit.mp3'); // Play brick hit sound.
    // Randomly drop a power-up when the brick is removed.
    const generalDropChance = 0.25;
    final random = Random();

    if (random.nextDouble() < generalDropChance) {
      final disadvantages = [
        PowerUpType.invertedControls,
        PowerUpType.paddleShort,
        PowerUpType.shrinkBall,
        PowerUpType.paddleFreeze,
        PowerUpType.ballInvisible,
      ];

      // In levels 4 and 5, there's a high chance of getting a disadvantage.
      if (game.currentLevel >= 4 && random.nextDouble() < 0.5) { // 50% chance for a disadvantage
        final powerUpType = disadvantages[random.nextInt(disadvantages.length)];
        game.add(PowerUp(position: position, type: powerUpType));
      } else {
        // Otherwise, drop any power-up, but exclude the disadvantages to avoid double-dipping.
        final allPowerUps = PowerUpType.values.toList();
        allPowerUps.removeWhere((type) => disadvantages.contains(type));
        
        final powerUpType = allPowerUps[random.nextInt(allPowerUps.length)];
        game.add(PowerUp(position: position, type: powerUpType));
      }
    }
  }
}
