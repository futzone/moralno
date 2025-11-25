import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:moralno/src/core/constants/assets.dart';

/// Opponent player component for multiplayer games
/// Renders and updates the position of remote players
class OpponentPlayer extends SpriteComponent with CollisionCallbacks {
  final String playerId;
  double health = 100.0;
  final double maxHealth = 100.0;

  OpponentPlayer({
    required this.playerId,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load(AppAssets.shotgun);

    // Add collision hitbox
    add(CircleHitbox(radius: 32, position: Vector2.zero()));

    print('Opponent $playerId loaded with hitbox');
  }

  void updatePosition(Vector2 newPosition) {
    position = newPosition;
  }

  void updateRotation(double newAngle) {
    angle = newAngle;
  }

  void updateHealth(double newHealth) {
    health = newHealth.clamp(0.0, maxHealth);
  }

  void takeDamage(double damage) {
    health = (health - damage).clamp(0.0, maxHealth);
    print('Opponent $playerId took $damage damage, health: $health');
  }

  bool get isDead => health <= 0;

  @override
  void update(double dt) {
    super.update(dt);

    // Opponents are updated via network messages, not locally
  }
}
