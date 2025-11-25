import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../screens/game_screen.dart';
 import 'player.dart';

class DarknessOverlay extends PositionComponent {
  final MyGame game;
  final Player player;
  late Paint _darknessPaint;

  // Yorug'lik radiusi (10m degandingiz, pikselda taxminan 150-200)
  final double lightRadius = 300.0;

  DarknessOverlay({required this.game, required this.player});

  @override
  Future<void> onLoad() async {
    // Qora rang, biroz shaffoflik bilan (agar to'liq qora kerak bo'lsa 0xFF000000)
    _darknessPaint = Paint()..color = const Color(0xFF000000);

    // Viewport o'lchamiga moslashamiz
    size = game.camera.viewport.virtualSize;
  }

  @override
  void render(Canvas canvas) {
    if (!player.isMounted) return;

    // --- O'ZGARISH SHU YERDA ---
    // worldToScreen funksiyasi o'rniga qo'lda hisoblaymiz:

    // 1. Kameraning ko'rish markazi (World koordinatasida)
    final Vector2 cameraPos = game.camera.viewfinder.position;

    // 2. Ekran o'lchami va markazi (Screen koordinatasida)
    final Vector2 screenSize = game.camera.viewport.virtualSize;
    final Vector2 screenCenter = screenSize / 2;

    // 3. Zoom (kattalashtirish) darajasi
    final double zoom = game.camera.viewfinder.zoom;

    // 4. Playerning ekrandagi joyini topish formulasi:
    // (PlayerWorld - CameraWorld) * Zoom + ScreenCenter
    final Vector2 screenPosition = screenCenter + (player.position - cameraPos) * zoom;

    // ----------------------------

    // Qatlamni ochamiz
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.x, size.y), Paint());

    // 1. Qora fon
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), _darknessPaint);

    // 2. Player turgan joyni teshib o'tamiz
    final holePaint = Paint()
      ..blendMode = BlendMode.clear
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20); // Yumshoq chetlar

    canvas.drawCircle(
      Offset(screenPosition.x, screenPosition.y),
      lightRadius,
      holePaint,
    );

    canvas.restore();
  }
  @override
  void update(double dt) {
    super.update(dt);
    // Viewport o'lchami o'zgarsa (masalan oyna aylantirilganda) yangilash
    size = game.camera.viewport.virtualSize;
  }
}