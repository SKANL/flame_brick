// paddle.dart
// This file defines the Paddle component for the Brick Breaker game.

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/power_up.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/pages/brick_breaker_game_page.dart';

class Paddle extends RectangleComponent with CollisionCallbacks {
  final BrickBreakerGamePage game;

  Paddle({required super.position, required super.size, required this.game})
      : super(anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // DOOM theme: steel gray paddle
    paint = Paint()..color = const Color(0xFF696969);
    add(RectangleHitbox()); // Add a hitbox for collision detection.
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    // Handle collision with power-up.
    if (other is PowerUp) {
      game.applyPowerUp(other.type); // Apply the power-up effect.
      other.removeFromParent(); // Remove the power-up from the game.
    }
  }
}
