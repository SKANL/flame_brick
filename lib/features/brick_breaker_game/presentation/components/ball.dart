import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/paddle.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/brick.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/bottom_shield.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/pages/brick_breaker_game_page.dart';

class Ball extends CircleComponent with CollisionCallbacks {
  Vector2 velocity = Vector2.zero();
  final BrickBreakerGamePage game;
  bool isFireBall = false;
  bool isHeavyBall = false;
  bool _isInvisible = false;

  bool get isInvisible => _isInvisible;
  set isInvisible(bool value) {
    _isInvisible = value;
    // DOOM theme: invisible ball is very faint orange
    paint.color = value ? const Color(0xFFFF6600).withOpacity(0.2) : const Color(0xFFFF6600);
  }

  Ball({required super.position, required double radius, required this.velocity, required this.game})
      : super(radius: radius, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // DOOM theme: infernal orange ball
    paint = Paint()..color = const Color(0xFFFF6600);
    add(CircleHitbox()); // Add a hitbox for collision detection.
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    // Handle collision with paddle.
    if (other is Paddle) {
      velocity.y *= -1; // Reflect ball vertically.
    } 
    // Handle collision with brick.
    else if (other is Brick) {
      if (!isFireBall && !isHeavyBall) {
        velocity.y *= -1; // Reflect ball vertically only if not fire ball or heavy ball.
      }
      other.removeFromParent(); // Remove the brick.
      game.onBrickBroken(other); // Notify the game that a brick was broken for combo logic.
    }
    // Handle collision with bottom shield.
    else if (other is BottomShield) {
      velocity.y *= -1; // Reflect ball vertically.
    }
  }
}