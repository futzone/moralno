import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flame_audio/flame_audio.dart';
import '../models/player_data.dart';
import '../core/constants/assets.dart';
import 'join_game_screen.dart';
import 'host_game_screen.dart';
import 'game_wrapper.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    _playMenuMusic();
  }

  Future<void> _playMenuMusic() async {
    try {
      await FlameAudio.bgm.initialize();
      // Try to play, but don't fail if browser blocks autoplay
      await FlameAudio.bgm.play(AppAssets.menuMusic, volume: 1.0);
    } catch (e) {
      // Silently ignore autoplay errors - music will play after user interaction
      print('Menu music will play after user interaction');
    }
  }

  @override
  void dispose() {
    FlameAudio.bgm.stop();
    super.dispose();
  }

  Future<PlayerData?> _getPlayerData() async {
    final box = await Hive.openBox<PlayerData>('playerData');
    return box.get('local_player');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Game Title
                  const Text(
                    'MORALNO',
                    style: TextStyle(
                      fontFamily: 'Quantico',
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 12,
                      shadows: [
                        Shadow(
                          blurRadius: 30,
                          color: Color(0xFF00d4ff),
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Welcome Message & Score
                  FutureBuilder<PlayerData?>(
                    future: _getPlayerData(),
                    builder: (context, snapshot) {
                      final username = snapshot.data?.username ?? 'Player';
                      final score = snapshot.data?.totalScore ?? 0;

                      return Column(
                        children: [
                          Text(
                            'Welcome, $username',
                            style: const TextStyle(
                              fontFamily: 'Quantico-Regular',
                              fontSize: 20,
                              color: Color(0xFF00d4ff),
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00d4ff).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFF00d4ff).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Color(0xFFffd700),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'SCORE: $score',
                                  style: const TextStyle(
                                    fontFamily: 'Quantico',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 80),

                  // Menu Buttons
                  _MenuButton(
                    label: 'START GAME',
                    subtitle: 'Play against AI',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const GameWrapper(
                            gameMode: GameMode.singlePlayer,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  _MenuButton(
                    label: 'JOIN GAME',
                    subtitle: 'Connect to a friend',
                    icon: Icons.group_add_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const JoinGameScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  _MenuButton(
                    label: 'HOST GAME',
                    subtitle: 'Create a server',
                    icon: Icons.wifi_tethering_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const HostGameScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;

  const _MenuButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.1),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFF00d4ff).withOpacity(0.3),
              width: 2,
            ),
          ),
          elevation: 0,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF00d4ff).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 32, color: const Color(0xFF00d4ff)),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Quantico',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Quantico-Regular',
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: const Color(0xFF00d4ff).withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}
