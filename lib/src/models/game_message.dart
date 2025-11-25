import 'dart:convert';

enum MessageType {
  playerJoin,
  playerMove,
  playerShoot,
  bulletHit,
  healthUpdate,
  gameOver,
  playerLeave,
  restartGame,
  matchOver,
}

class GameMessage {
  final MessageType type;
  final String playerId;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  GameMessage({
    required this.type,
    required this.playerId,
    required this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'playerId': playerId,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory GameMessage.fromJson(Map<String, dynamic> json) {
    return GameMessage(
      type: MessageType.values.firstWhere((e) => e.name == json['type']),
      playerId: json['playerId'],
      data: json['data'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory GameMessage.fromJsonString(String jsonString) {
    return GameMessage.fromJson(jsonDecode(jsonString));
  }

  // Helper factory methods for common messages
  factory GameMessage.playerMove({
    required String playerId,
    required double x,
    required double y,
    required double angle,
  }) {
    return GameMessage(
      type: MessageType.playerMove,
      playerId: playerId,
      data: {'x': x, 'y': y, 'angle': angle},
    );
  }

  factory GameMessage.playerShoot({
    required String playerId,
    required double x,
    required double y,
    required double angle,
  }) {
    return GameMessage(
      type: MessageType.playerShoot,
      playerId: playerId,
      data: {'x': x, 'y': y, 'angle': angle},
    );
  }

  factory GameMessage.bulletHit({
    required String shooterId,
    required String targetId,
    required double damage,
  }) {
    return GameMessage(
      type: MessageType.bulletHit,
      playerId: shooterId,
      data: {'targetId': targetId, 'damage': damage},
    );
  }

  factory GameMessage.healthUpdate({
    required String playerId,
    required double health,
  }) {
    return GameMessage(
      type: MessageType.healthUpdate,
      playerId: playerId,
      data: {'health': health},
    );
  }

  factory GameMessage.gameOver({
    required String winnerId,
    required String loserId,
  }) {
    return GameMessage(
      type: MessageType.gameOver,
      playerId: winnerId,
      data: {'loserId': loserId},
    );
  }

  factory GameMessage.restartGame({required String playerId}) {
    return GameMessage(
      type: MessageType.restartGame,
      playerId: playerId,
      data: {},
    );
  }
}
