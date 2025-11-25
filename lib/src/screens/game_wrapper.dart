import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flame_audio/flame_audio.dart';
import '../network/websocket_server.dart';
import '../network/websocket_client.dart';
import '../widgets/game_over_dialog.dart';
import 'game_screen.dart';
import 'main_menu_screen.dart';

enum GameMode { singlePlayer, multiplayerHost, multiplayerClient }

class GameWrapper extends StatefulWidget {
  final GameMode gameMode;
  final WebSocketServer? server;
  final WebSocketClient? client;

  const GameWrapper({
    super.key,
    required this.gameMode,
    this.server,
    this.client,
  });

  @override
  State<GameWrapper> createState() => _GameWrapperState();
}

class _GameWrapperState extends State<GameWrapper> {
  late MyGame game;
  bool _gameOverShown = false;

  @override
  void initState() {
    super.initState();
    game = MyGame(
      gameMode: widget.gameMode,
      server: widget.server,
      client: widget.client,
      onGameOver: _handleGameOver,
      onRestart: _handleRestart,
    );
  }

  void _handleRestart() {
    if (mounted) {
      Navigator.of(context).pop(); // Close dialog
      setState(() {
        _gameOverShown = false;
      });
    }
  }

  void _handleGameOver(bool isWinner) {
    if (_gameOverShown) return;
    _gameOverShown = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final isLastRound = game.currentRound >= game.maxRounds;

        return GameOverDialog(
          isWinner: isWinner,
          currentRound: game.currentRound,
          maxRounds: game.maxRounds,
          score:
              0, // Score is saved in GameScreen, this is just for display if we passed it.
          // Since we didn't pass score to callback yet, let's just show 0 or update logic later.
          // For now, let's just fix the syntax error.
          onNewGame: () async {
            // Stop game music
            await FlameAudio.bgm.stop();

            if (!mounted) return;
            Navigator.of(context).pop(); // Close dialog
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MainMenuScreen()),
            );
          },
          onTryAgain: () async {
            if (isLastRound) {
              // Stop game music
              await FlameAudio.bgm.stop();

              if (!mounted) return;
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainMenuScreen()),
              );
            } else {
              // Next Round
              game.requestRestart();
              // Dialog will be closed by onRestart callback
            }
          },
        );
      },
    );
  }

  @override
  void dispose() {
    // Clean up network resources
    widget.server?.dispose();
    widget.client?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        // Handle back button
        await FlameAudio.bgm.stop();
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainMenuScreen()),
          );
        }
      },
      child: GameWidget(game: game),
    );
  }
}
