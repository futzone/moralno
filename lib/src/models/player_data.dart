import 'package:hive/hive.dart';

part 'player_data.g.dart';

@HiveType(typeId: 0)
class PlayerData extends HiveObject {
  @HiveField(0)
  String username;

  @HiveField(1)
  int gamesPlayed;

  @HiveField(2)
  int wins;

  @HiveField(3)
  int losses;

  PlayerData({
    required this.username,
    this.gamesPlayed = 0,
    this.wins = 0,
    this.losses = 0,
    this.totalScore = 0,
  });

  @HiveField(4, defaultValue: 0)
  int totalScore;
}
