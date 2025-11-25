import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'player.dart';
import 'opponent_player.dart';

class Bullet extends CircleComponent with CollisionCallbacks {
  final double speed = 900;
  final Vector2 velocity;
  final String ownerId;
  double lifeTime = 0;

  Bullet({
    required Vector2 position,
    required double angle,
    required this.ownerId,
  }) : velocity = Vector2(cos(angle), sin(angle)) * 900,
       super(
         position: position,
         radius: 2,
         anchor: Anchor.center,
         paint: Paint()..color = const Color(0xFFFFD700),
       ) {
    add(CircleHitbox());
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (other is Player && other.playerId != ownerId && !other.isDead) {
      // Calculate offset from player center
      final offset = position - other.position;
      final absX = offset.x.abs();
      final absY = offset.y.abs();

      // Damage zones based on distance: -100, -50, -20, -10, -5
      double getDamageForAxis(double distance) {
        if (distance < 5) return 100.0; // Center: -100
        if (distance < 10) return 50.0; // Near center: -50
        if (distance < 15) return 20.0; // Mid: -20
        if (distance < 25) return 10.0; // Edge: -10
        return 5.0; // Far edge: -5
      }

      // Calculate damage for both X and Y, take average
      final damageX = getDamageForAxis(absX);
      final damageY = getDamageForAxis(absY);
      final damage = (damageX + damageY) / 2;

      print(
        'HIT ${other.playerId}! Offset: (${offset.x.toStringAsFixed(1)}, ${offset.y.toStringAsFixed(1)}) -> ${damage.toInt()} damage',
      );

      other.takeDamage(damage);
      removeFromParent();
      other.takeDamage(damage);
      removeFromParent();
    } else if (other is OpponentPlayer &&
        other.playerId != ownerId &&
        !other.isDead) {
      // Visual feedback only - damage is calculated by the victim
      removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    position += velocity * dt;

    lifeTime += dt;
    if (lifeTime > 1.5) {
      removeFromParent();
    }
  }
}
