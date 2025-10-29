import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

class BottomShield extends RectangleComponent with CollisionCallbacks {
  BottomShield({required super.position, required super.size})
      : super(anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // DOOM theme: toxic green shield
    paint = Paint()..color = const Color(0xFF39FF14).withOpacity(0.5);
    add(RectangleHitbox());
  }
}
