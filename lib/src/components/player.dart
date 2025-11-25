import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:moralno/src/core/constants/assets.dart';
import 'bullet.dart';

class Player extends SpriteComponent with CollisionCallbacks {
  // --- SOZLAMALAR ---
  final double _speed = 150;
  final double _rotationSpeed = 8.0;
  final double _moveSmoothness = 0.15;

  // O'q otish sozlamalari
  final double _shootInterval = 1.0; // 1 sekundda 1 marta
  int ammo = 20; // Jami o'qlar soni

  // QUROL JOYLASHUVI (OFFSET)
  final Vector2 _gunOffset = Vector2(30, 15);

  // --- HEALTH SYSTEM ---
  double health = 100.0;
  final double maxHealth = 100.0;

  // --- BOT AI ---
  final bool isBot;
  final Random _random = Random();
  double _botThinkTimer = 0;
  double _botThinkInterval = 2.0; // Bot har 2 sekundda qaror qabul qiladi
  Vector2 _botTargetPosition = Vector2.zero();

  // --- MULTIPLAYER ---
  String playerId;
  Player? targetPlayer; // Bot uchun nishon
  Function(double)? onHealthChanged;

  // --- HOLATLAR ---
  Vector2 _targetDirection = Vector2.zero();
  Vector2 _currentVelocity = Vector2.zero();
  double _targetAngle = 0.0;
  double _timeSinceLastShot = 0.0;

  Rect? _mapBounds;

  Player({
    required Vector2 position,
    required Vector2 size,
    this.isBot = false,
    String? playerId,
  }) : playerId = playerId ?? DateTime.now().millisecondsSinceEpoch.toString(),
       super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load(AppAssets.shotgun);
    angle = 0;
    _targetAngle = 0;
    _timeSinceLastShot = _shootInterval;

    // Add collision hitbox with proper radius
    // Player size is 64x64, so radius should be 32
    add(CircleHitbox(radius: 32, position: Vector2.zero()));

    print('Player $playerId loaded with hitbox radius 32');
  }

  void setMapBounds(double width, double height) {
    _mapBounds = Rect.fromLTWH(
      size.x / 2,
      size.y / 2,
      width - size.x,
      height - size.y,
    );
  }

  void setMoveDirection(Vector2 direction) {
    _targetDirection = direction;
  }

  void setJoystickAngle(Vector2 delta) {
    if (!delta.isZero()) {
      _targetAngle = atan2(delta.y, delta.x);
    }
  }

  void takeDamage(double damage) {
    health = (health - damage).clamp(0, maxHealth);
    onHealthChanged?.call(health);
    print('Player $playerId took $damage damage. Health: $health');
  }

  bool get isDead => health <= 0;

  void shoot() {
    if (ammo <= 0) {
      if (!isBot) {
        FlameAudio.play(AppAssets.noBullet, volume: 0.8);
      }
      return;
    }

    if (_timeSinceLastShot < _shootInterval) {
      return;
    }

    // --- O'Q OTISH MANTIG'I ---
    if (!isBot) {
      FlameAudio.play(AppAssets.shotgunAudio, volume: 1);
    }

    Vector2 rotatedOffset = _gunOffset.clone()..rotate(angle);
    Vector2 spawnPosition = position + rotatedOffset;

    final bullet = Bullet(
      position: spawnPosition,
      angle: angle,
      ownerId: playerId, // IMPORTANT: Use playerId so bot bullets have bot's ID
    );
    parent?.add(bullet);

    ammo--;
    _timeSinceLastShot = 0;

    print('$playerId shot bullet with ownerId: $playerId');
  }

  void _updateBotAI(double dt) {
    if (!isBot || targetPlayer == null) return;

    _botThinkTimer += dt;

    // Bot har X sekundda yangi qaror qabul qiladi
    if (_botThinkTimer >= _botThinkInterval) {
      _botThinkTimer = 0;

      // 70% ehtimol bilan o'yinchiga qarab harakat qiladi
      if (_random.nextDouble() < 0.7) {
        _botTargetPosition = targetPlayer!.position.clone();
      } else {
        // 30% ehtimol bilan tasodifiy nuqtaga boradi
        if (_mapBounds != null) {
          _botTargetPosition = Vector2(
            _mapBounds!.left + _random.nextDouble() * _mapBounds!.width,
            _mapBounds!.top + _random.nextDouble() * _mapBounds!.height,
          );
        }
      }
    }

    // O'yinchiga qarab nishon olish
    final directionToPlayer = targetPlayer!.position - position;
    if (directionToPlayer.length > 0) {
      _targetAngle = atan2(directionToPlayer.y, directionToPlayer.x);

      // Agar o'yinchi yaqin bo'lsa (300px ichida), otish
      if (directionToPlayer.length < 300 && _random.nextDouble() < 0.3) {
        shoot();
      }
    }

    // Maqsadga qarab harakat
    final directionToTarget = _botTargetPosition - position;
    if (directionToTarget.length > 50) {
      _targetDirection = directionToTarget.normalized();
    } else {
      _targetDirection = Vector2.zero();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    _timeSinceLastShot += dt;

    // Bot AI
    if (isBot) {
      _updateBotAI(dt);
    }

    // Rotation
    final double shortestAngle = (_targetAngle - angle + pi) % (2 * pi) - pi;
    angle += shortestAngle * _rotationSpeed * dt;

    // Movement
    Vector2 targetVelocity = _targetDirection.normalized() * _speed;
    _currentVelocity.lerp(targetVelocity, _moveSmoothness);

    if (_currentVelocity.length < 10) _currentVelocity = Vector2.zero();

    Vector2 newPosition = position + (_currentVelocity * dt);

    if (_mapBounds != null) {
      position = Vector2(
        newPosition.x.clamp(_mapBounds!.left, _mapBounds!.right),
        newPosition.y.clamp(_mapBounds!.top, _mapBounds!.bottom),
      );
    } else {
      position = newPosition;
    }
  }
}
