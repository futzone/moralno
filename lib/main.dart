import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:moralno/src/models/player_data.dart';
import 'package:moralno/src/screens/main_menu_screen.dart';
import 'package:moralno/src/screens/username_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(PlayerDataAdapter());

  // Set landscape orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Enable fullscreen
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const MoralnoApp());
}

class MoralnoApp extends StatelessWidget {
  const MoralnoApp({super.key});

  Future<bool> _hasUsername() async {
    try {
      final box = await Hive.openBox<PlayerData>('playerData');
      final playerData = box.get('player');
      return playerData != null && playerData.username.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moralno',
      theme: ThemeData(primarySwatch: Colors.blue, brightness: Brightness.dark),
      home: FutureBuilder<bool>(
        future: _hasUsername(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final hasUsername = snapshot.data ?? false;
          return hasUsername ? const MainMenuScreen() : const UsernameScreen();
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
