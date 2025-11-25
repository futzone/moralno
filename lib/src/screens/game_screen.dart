import 'dart:async';
import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/experimental.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:moralno/src/core/constants/assets.dart';
import 'package:moralno/src/network/websocket_client.dart';
import 'package:moralno/src/network/websocket_server.dart';
import 'package:moralno/src/screens/game_wrapper.dart';
import 'package:moralno/src/models/game_message.dart';
import 'package:moralno/src/models/player_data.dart';
import 'package:moralno/src/models/game_history.dart';
import 'package:hive/hive.dart';

import '../components/overlay.dart';
import '../components/player.dart';
import '../components/opponent_player.dart';
import '../components/bullet.dart';

const List<String> csgoNames = [
  'BOT Asil',
  'BOT Meron',
  'BOT Amir',
  'BOT Tim',
  'BOT Victor',
  'BOT Stone',
  'BOT Messi',
  'BOT Ahmad',
  'BOT Mic',
  'BOT Zeze',
  'BOT Bean',
  'BOT Killer',
  'BOT Jokker',
  'BOT Oybek',
  'BOT Astra',
  'BOT Xarrom',
  'BOT Chamber',
  'BOT Neon',
  'BOT Fade',
  'BOT Harbor',
];

class MyGame extends FlameGame with HasCollisionDetection {
  late Player player;
  PositionComponent? opponent;
  late SpriteComponent map;

  @override
  late final World world;

  // Game Mode
  final GameMode gameMode;
  final WebSocketServer? server;
  final WebSocketClient? client;
  final Function(bool isWinner)? onGameOver;

  // UI Components
  late JoystickComponent joystick;
  late HudButtonComponent shootBtn;
  late TextComponent ammoText;
  late TextComponent playerHealth;
  late TextComponent enemyNameText;
  late TextComponent opponentHealth;
  late HudButtonComponent upBtn, downBtn, leftBtn, rightBtn;

  bool isUp = false;
  bool isDown = false;
  bool isLeft = false;
  bool isRight = false;

  final double mapWidth = 3000;
  final double mapHeight = 2000;

  final double startX = 0;
  final double startY = 16;
  final double spacing = 10;

  bool gameOver = false;
  String botName = '';

  // Network Sync
  double _lastNetworkUpdate = 0;
  final double _networkUpdateInterval = 0.05; // 50ms
  StreamSubscription? _networkSubscription;

  // Rounds & Scoring
  int currentRound = 1;
  final int maxRounds = 15;
  int bulletsFired = 0;

  // Callbacks
  final VoidCallback? onRestart;

  MyGame({
    required this.gameMode,
    this.server,
    this.client,
    this.onGameOver,
    this.onRestart,
  });

  @override
  Future<void> onLoad() async {
    final viewSize = camera.viewport.virtualSize;

    try {
      await FlameAudio.bgm.stop();
      await FlameAudio.bgm.play(AppAssets.gameMusic, volume: 0.3);
    } catch (e) {
      print('Error playing game music: $e');
    }

    await FlameAudio.audioCache.load(AppAssets.shotgunAudio);
    await FlameAudio.audioCache.load(AppAssets.noBullet);

    // Setup health callback
    final random = Random();
    final randomX = random.nextDouble() * (mapWidth - 100) + 50;
    final randomY = random.nextDouble() * (mapHeight - 100) + 50;

    player = Player(
      position: Vector2(randomX, randomY),
      size: Vector2(80, 80),
      isBot: false,
      playerId:
          'player_${random.nextInt(1000)}', // Add random suffix for uniqueness
    );
    player.onHealthChanged = (health) {
      print('Local player health changed to $health. Sending update.');
      _sendHealthUpdate(health);
    };

    world = World();
    camera = CameraComponent.withFixedResolution(
      width: 1280,
      height: 720,
      world: world,
    );
    camera.viewfinder.anchor = Anchor.center;

    // Ammo icon and count (24px spacing after exit button)
    final ammoStartX = startX + 80; // exit button (40px) + spacing (24px)
    final icon = SpriteComponent()
      ..sprite = await loadSprite('bullet.png')
      ..size = Vector2(40, 40)
      ..priority = 100
      ..position = Vector2(ammoStartX, startY);

    ammoText =
        TextComponent(
            text: '20',
            textRenderer: TextPaint(
              style: const TextStyle(
                fontFamily: boldFamily,
                color: Colors.white,
                fontSize: 24,
              ),
            ),
          )
          ..position = Vector2(ammoStartX + 48, startY + 4)
          ..priority = 100;

    // Enemy name at top center
    enemyNameText =
        TextComponent(
            text: '',
            textRenderer: TextPaint(
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: boldFamily,
              ),
            ),
          )
          ..position = Vector2(viewSize.x / 1.5 - 50, startY + 8)
          ..priority = 100;

    // Opponent health (below enemy name at top center)
    opponentHealth =
        TextComponent(
            text: '',
            textRenderer: TextPaint(
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 18,
                fontFamily: boldFamily,
              ),
            ),
          )
          ..position = Vector2(viewSize.x / 1.5 - 50, startY + 35)
          ..priority = 100;

    // Player health icon and number (top right)
    final healthIcon = SpriteComponent()
      ..sprite = await loadSprite('heart.png')
      ..size = Vector2(40, 40)
      ..priority = 100
      ..position = Vector2((viewSize.x / 2) - 150, startY);

    playerHealth =
        TextComponent(
            text: '100',
            textRenderer: TextPaint(
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: boldFamily,
              ),
            ),
          )
          ..position = Vector2((viewSize.x / 2) - 100, startY + 8)
          ..priority = 100;

    camera.viewport.addAll([icon, ammoText]);
    camera.viewport.add(enemyNameText);
    camera.viewport.add(opponentHealth);
    camera.viewport.addAll([healthIcon, playerHealth]);

    // Map
    map = SpriteComponent()
      ..sprite = await loadSprite(AppAssets.map)
      ..size = Vector2(mapWidth, mapHeight)
      ..priority = 0;
    world.add(map);

    // Player initialized above
    player.setMapBounds(mapWidth, mapHeight);
    world.add(player);

    // Add opponent based on game mode
    if (gameMode == GameMode.singlePlayer) {
      // Generate random bot name
      final random = Random();
      botName = csgoNames[random.nextInt(csgoNames.length)];

      // Add bot opponent
      final bot = Player(
        position: Vector2(mapWidth / 4, mapHeight / 4),
        size: Vector2(80, 80),
        isBot: true,
        playerId: botName,
      );
      bot.setMapBounds(mapWidth, mapHeight);
      bot.targetPlayer = player;
      opponent = bot;
      world.add(opponent!);

      // Update enemy name display
      enemyNameText.text = botName;

      print('Bot spawned: $botName with ID: ${bot.playerId}');
    } else if (gameMode == GameMode.multiplayerHost ||
        gameMode == GameMode.multiplayerClient) {
      // Multiplayer: create opponent player
      opponent = OpponentPlayer(
        position: Vector2(mapWidth / 4, mapHeight / 4),
        size: Vector2(80, 80),
        playerId: 'opponent',
      );
      // OpponentPlayer doesn't have setMapBounds, but it's fine
      world.add(opponent!);

      botName = 'Enemy Player';
      enemyNameText.text = botName;

      print('Multiplayer opponent created (OpponentPlayer)');
    }

    // Camera logic
    camera.follow(player, maxSpeed: 1000);
    camera.setBounds(
      Rectangle.fromLTWH(0, 0, mapWidth, mapHeight),
      considerViewport: true,
    );

    add(world);
    add(camera);

    await _initUI();
    _setupNetworkSync();
  }

  Future<void> _initUI() async {
    final viewSize = camera.viewport.virtualSize;
    final hudPriority = 100;

    // Darkness overlay
    final darkness = DarknessOverlay(game: this, player: player);
    darkness.priority = 90;
    camera.viewport.add(darkness);

    // Joystick
    joystick = JoystickComponent(
      knob: CircleComponent(
        radius: 32,
        paint: Paint()..color = const Color(0xFFFFFFFF),
      ),
      background: CircleComponent(
        radius: 60,
        paint: Paint()..color = const Color(0x44FFFFFF),
      ),
      margin: const EdgeInsets.only(left: 40, bottom: 40),
      priority: hudPriority,
    );

    // Shoot button
    shootBtn = HudButtonComponent(
      button: SpriteComponent()
        ..sprite = await loadSprite(AppAssets.shoot)
        ..height = 100
        ..width = 100,
      margin: const EdgeInsets.only(right: 60, bottom: 260),
      onPressed: () {
        player.shoot();
        bulletsFired++;
        _sendShootMessage();
      },
      priority: hudPriority,
    );

    // Movement buttons
    HudButtonComponent createBtn(
      PositionComponent icon,
      Vector2 pos,
      Function(bool) onAction,
    ) {
      return HudButtonComponent(
        button: icon,
        position: pos,
        onPressed: () => onAction(true),
        onReleased: () => onAction(false),
        onCancelled: () => onAction(false),
        priority: hudPriority,
      );
    }

    final btnBaseX = viewSize.x - 150;
    final btnBaseY = viewSize.y - 150;

    upBtn = createBtn(
      SpriteComponent()
        ..sprite = await loadSprite("touch-top.png")
        ..height = 100
        ..width = 100,
      Vector2(btnBaseX, btnBaseY - 60),
      (v) => isUp = v,
    );
    downBtn = createBtn(
      SpriteComponent()
        ..sprite = await loadSprite("touch-bottom.png")
        ..height = 100
        ..width = 100,
      Vector2(btnBaseX, btnBaseY + 60),
      (v) => isDown = v,
    );
    leftBtn = createBtn(
      SpriteComponent()
        ..sprite = await loadSprite("touch-left.png")
        ..height = 100
        ..width = 100,
      Vector2(btnBaseX - 60, btnBaseY),
      (v) => isLeft = v,
    );
    rightBtn = createBtn(
      SpriteComponent()
        ..sprite = await loadSprite("touch-right.png")
        ..height = 100
        ..width = 100,
      Vector2(btnBaseX + 60, btnBaseY),
      (v) => isRight = v,
    );

    camera.viewport.add(joystick);
    camera.viewport.add(shootBtn);
    camera.viewport.addAll([upBtn, downBtn, leftBtn, rightBtn]);
  }

  void _checkGameOver() {
    if (gameOver) return;

    if (player.isDead) {
      gameOver = true;
      _showGameOver(false);
    } else if (opponent != null) {
      if (opponent is Player && (opponent as Player).isDead) {
        gameOver = true;
        _showGameOver(true);
      } else if (opponent is OpponentPlayer &&
          (opponent as OpponentPlayer).isDead) {
        gameOver = true;
        _showGameOver(true);
      }
    }
  }

  void _showGameOver(bool isWinner) {
    pauseEngine();

    // Calculate score
    int roundScore = 0;
    if (isWinner) {
      if (bulletsFired <= 1) {
        roundScore = 10;
      } else if (bulletsFired <= 3) {
        roundScore = 7;
      } else {
        roundScore = 3;
      }
      _saveRoundHistory(isWinner, roundScore);
    } else {
      _saveRoundHistory(isWinner, 0);
    }

    onGameOver?.call(isWinner);
    print('Game Over! Winner: $isWinner, Score: $roundScore');
  }

  Future<void> _saveRoundHistory(bool isWinner, int score) async {
    try {
      final historyBox = await Hive.openBox<GameHistory>('gameHistory');
      final playerBox = Hive.box<PlayerData>('playerData');
      final playerData = playerBox.get('local_player');

      if (playerData != null) {
        // Update total score
        playerData.totalScore += score;
        await playerData.save();

        // Save history
        final history = GameHistory(
          enemyName: botName,
          isWin: isWinner,
          score: score,
          createdAt: DateTime.now(),
        );
        await historyBox.add(history);
      }
    } catch (e) {
      print('Error saving history: $e');
    }
  }

  void requestRestart() {
    if (gameMode == GameMode.singlePlayer) {
      _resetGame();
    } else {
      final message = GameMessage.restartGame(playerId: player.playerId);
      _broadcastMessage(message);
      _resetGame();
    }
  }

  void _resetGame() {
    // Increment round
    currentRound++;
    bulletsFired = 0;
    gameOver = false;

    // Reset positions
    final random = Random();
    final randomX = random.nextDouble() * (mapWidth - 100) + 50;
    final randomY = random.nextDouble() * (mapHeight - 100) + 50;

    player.position = Vector2(randomX, randomY);
    player.health = 100;
    player.ammo =
        30; // Reset ammo to default? Assuming 30 or whatever initial was.
    // Actually initial ammo wasn't set in onLoad explicitly, let's assume Player class handles it or we set it here.
    // Checking Player class... it has default ammo. Let's set it.

    if (opponent is Player) {
      final op = opponent as Player;
      op.health = 100;
      op.position = Vector2(mapWidth / 4, mapHeight / 4); // Randomize this too?
      // For bot/opponent, let's randomize if possible or keep simple.
      // If multiplayer, opponent position will be synced via network.
    } else if (opponent is OpponentPlayer) {
      (opponent as OpponentPlayer).updateHealth(100);
    }

    // Resume engine
    resumeEngine();

    // Notify UI to close dialog
    onRestart?.call();

    // Send initial position update if multiplayer
    if (gameMode != GameMode.singlePlayer) {
      _sendPositionUpdate();
      _sendHealthUpdate(100);
    }
  }

  void _setupNetworkSync() {
    final box = Hive.box<PlayerData>('playerData');
    final localPlayerName = box.get('local_player')?.username ?? 'Player';
    // Keep the random suffix we generated in onLoad, but maybe update the base name?
    // Actually, let's just use the name from Hive but append a random ID if it's not unique enough.
    // For now, let's trust the onLoad ID for logic, but send the name for display.
    // player.playerId = localPlayerName; // DON'T overwrite the unique ID with just the name

    // Send join message
    final joinMessage = GameMessage(
      type: MessageType.playerJoin,
      playerId: player.playerId, // Use the unique ID
      data: {'name': localPlayerName}, // Send display name separately
    );

    if (gameMode == GameMode.multiplayerHost && server != null) {
      server!.broadcastToAll(joinMessage);
      _networkSubscription = server!.messages.listen(_handleNetworkMessage);
    } else if (gameMode == GameMode.multiplayerClient && client != null) {
      client!.send(joinMessage);
      _networkSubscription = client!.messages.listen(_handleNetworkMessage);
    }

    print('Network sync setup complete for $localPlayerName');
  }

  void _handleNetworkMessage(GameMessage message) {
    // print('Received message: ${message.type} from ${message.playerId}'); // Debug log
    try {
      if (message.type == MessageType.playerMove && opponent != null) {
        final x = message.data['x'] as double;
        final y = message.data['y'] as double;
        final angle = message.data['angle'] as double;

        opponent!.position = Vector2(x, y);
        opponent!.angle = angle;
      } else if (message.type == MessageType.playerJoin) {
        print('Player joined: ${message.data['name']}');
        final name = message.data['name'] as String;
        botName = name;
        enemyNameText.text = name;

        if (opponent is OpponentPlayer) {
          // We can't set playerId on OpponentPlayer easily as it is final,
          // but we can ignore it for now or recreate it.
          // For now, just updating the UI name is enough.
        } else if (opponent is Player) {
          (opponent as Player).playerId = name;
        }

        // If we are host, reply with our name so the client knows it
        if (gameMode == GameMode.multiplayerHost) {
          final box = Hive.box<PlayerData>('playerData');
          final localName = box.get('local_player')?.username ?? 'Host';
          // Only reply if the join message wasn't from us (avoid loop if we broadcast to self)
          if (name != localName) {
            final replyMsg = GameMessage(
              type: MessageType.playerJoin,
              playerId: localName,
              data: {'name': localName},
            );
            server!.broadcastToAll(replyMsg);
            print('Sent host name reply: $localName');
          }
        }
      } else if (message.type == MessageType.playerShoot) {
        // Play sound
        FlameAudio.play(AppAssets.shotgunAudio, volume: 0.8);

        // Spawn bullet
        final x = message.data['x'] as double;
        final y = message.data['y'] as double;
        final angle = message.data['angle'] as double;
        final shooterId = message.playerId;

        // Calculate spawn position (offset from shooter)
        // We don't have exact shooter instance here easily if it's not opponent,
        // but for 1v1 it is opponent.
        final bulletPos = Vector2(x, y); // Simplified: sender sends spawn pos

        final bullet = Bullet(
          position: bulletPos,
          angle: angle,
          ownerId: shooterId,
        );
        world.add(bullet);
      } else if (message.type == MessageType.healthUpdate) {
        final health = message.data['health'] as double;
        print('Received health update for ${message.playerId}: $health');
        if (opponent is OpponentPlayer) {
          (opponent as OpponentPlayer).updateHealth(health);
        } else if (opponent is Player) {
          (opponent as Player).health = health;
        }
      } else if (message.type == MessageType.restartGame) {
        print('Received restart request');
        _resetGame();
      }
    } catch (e) {
      print('Error handling network message: $e');
    }
  }

  void _sendShootMessage() {
    if (gameMode == GameMode.singlePlayer) return;

    // Calculate bullet spawn position same as Player class
    final gunOffset = Vector2(30, 15);
    Vector2 rotatedOffset = gunOffset.clone()..rotate(player.angle);
    Vector2 spawnPosition = player.position + rotatedOffset;

    final message = GameMessage.playerShoot(
      playerId: player.playerId,
      x: spawnPosition.x,
      y: spawnPosition.y,
      angle: player.angle,
    );

    _broadcastMessage(message);
  }

  void _sendHealthUpdate(double health) {
    if (gameMode == GameMode.singlePlayer) return;

    final message = GameMessage.healthUpdate(
      playerId: player.playerId,
      health: health,
    );

    _broadcastMessage(message);
  }

  void _broadcastMessage(GameMessage message) {
    if (gameMode == GameMode.multiplayerHost && server != null) {
      server!.broadcastToAll(message);
    } else if (gameMode == GameMode.multiplayerClient && client != null) {
      client!.send(message);
    }
  }

  void _sendPositionUpdate() {
    if (gameOver) return;

    final message = GameMessage.playerMove(
      playerId: player.playerId,
      x: player.position.x,
      y: player.position.y,
      angle: player.angle,
    );

    _broadcastMessage(message);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameOver) return;

    // Joystick rotation
    if (joystick.relativeDelta.length > 0.1) {
      player.setJoystickAngle(joystick.relativeDelta);
    }

    // Movement
    Vector2 moveDir = Vector2.zero();

    if (isUp) moveDir.y -= 1;
    if (isDown) moveDir.y += 1;
    if (isLeft) moveDir.x -= 1;
    if (isRight) moveDir.x += 1;

    if (moveDir.length > 0) {
      moveDir = moveDir.normalized();
    }

    player.setMoveDirection(moveDir);

    // Send position updates
    if ((gameMode == GameMode.multiplayerHost ||
            gameMode == GameMode.multiplayerClient) &&
        !gameOver) {
      _lastNetworkUpdate += dt;
      if (_lastNetworkUpdate >= _networkUpdateInterval) {
        _sendPositionUpdate();
        _lastNetworkUpdate = 0;
      }
    }

    // Update UI
    ammoText.text = '${player.ammo}';
    playerHealth.text = '${player.health.toInt()}';

    if (opponent != null) {
      if (opponent is Player) {
        opponentHealth.text = 'HP: ${(opponent as Player).health.toInt()}';
      } else if (opponent is OpponentPlayer) {
        opponentHealth.text =
            'HP: ${(opponent as OpponentPlayer).health.toInt()}';
      }
    }

    // Check game over
    _checkGameOver();
  }

  @override
  void onRemove() {
    _networkSubscription?.cancel();
    super.onRemove();
  }
}
