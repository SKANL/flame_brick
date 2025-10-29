// power_up.dart
// This file defines the PowerUp component for the Brick Breaker game.

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/domain/enums/power_up_type.dart';

class PowerUp extends CircleComponent with CollisionCallbacks {
  final PowerUpType type;
  final double _speed = 100; // Speed at which the power-up falls.

  PowerUp({required super.position, required this.type})
      : super(radius: 10, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    paint = Paint()..color = _getColorForType(type); // Set color based on power-up type.
    add(CircleHitbox()); // Add a hitbox for collision detection.
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += _speed * dt; // Make the power-up fall downwards.
  }

  // Returns a color associated with each power-up type.
  Color _getColorForType(PowerUpType type) {
    switch (type) {
      case PowerUpType.ballFast:
        return const Color(0xFFFF4500); // Fire orange (DOOM fire)
      case PowerUpType.ballSlow:
        return const Color(0xFF8B0000); // Dark red (blood)
      case PowerUpType.paddleLong:
        return const Color(0xFF696969); // Steel gray (metal)
      case PowerUpType.paddleShort:
        return const Color(0xFF5C4033); // Dark brown (rusty metal)
      case PowerUpType.fireBall:
        return const Color(0xFFFF6600); // Infernal orange
      case PowerUpType.extraBall:
        return const Color(0xFFFFAA00); // Bright orange (DOOM ammo)
      case PowerUpType.bottomShield:
        return const Color(0xFF39FF14); // Toxic green (radioactive)
      case PowerUpType.invertedControls:
        return const Color(0xFF2C0703); // Very dark brown (hell darkness)
      case PowerUpType.heavyBall:
        return const Color(0xFF4A4A4A); // Metallic gray (heavy metal)
      case PowerUpType.scoreMultiplier:
        return const Color(0xFFCC8800); // Gold orange (bonus)
      case PowerUpType.shrinkBall:
        return const Color(0xFF6B4423); // Brown (diminished)
      case PowerUpType.paddleFreeze:
        return const Color(0xFF1C0A00); // Almost black (frozen hell)
      case PowerUpType.ballInvisible:
        return const Color(0xFF8B0000).withOpacity(0.3); // Translucent blood red
    }
  }
}