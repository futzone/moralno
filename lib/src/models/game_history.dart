import 'package:hive/hive.dart';

part 'game_history.g.dart';

@HiveType(typeId: 1)
class GameHistory extends HiveObject {
  @HiveField(0)
  final String enemyName;

  @HiveField(1)
  final bool isWin;

  @HiveField(2)
  final int score;

  @HiveField(3)
  final DateTime createdAt;

  GameHistory({
    required this.enemyName,
    required this.isWin,
    required this.score,
    required this.createdAt,
  });
}
