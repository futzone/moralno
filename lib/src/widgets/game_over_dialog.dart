import 'package:flutter/material.dart';

class GameOverDialog extends StatelessWidget {
  final bool isWinner;
  final VoidCallback onNewGame;
  final VoidCallback onTryAgain;

  final int currentRound;
  final int maxRounds;
  final int score;

  const GameOverDialog({
    super.key,
    required this.isWinner,
    required this.onNewGame,
    required this.onTryAgain,
    this.currentRound = 1,
    this.maxRounds = 15,
    this.score = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isWinner
                ? [
                    const Color(0xFF1a1a2e),
                    const Color(0xFF16213e),
                    const Color(0xFF0f3460),
                  ]
                : [
                    const Color(0xFF2e1a1a),
                    const Color(0xFF3e1621),
                    const Color(0xFF460f0f),
                  ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isWinner
                ? const Color(0xFF00d4ff).withOpacity(0.5)
                : Colors.redAccent.withOpacity(0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isWinner
                  ? const Color(0xFF00d4ff).withOpacity(0.3)
                  : Colors.redAccent.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          // spacing: ,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          // mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (isWinner ? const Color(0xFF00d4ff) : Colors.redAccent)
                    .withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isWinner ? Icons.emoji_events_rounded : Icons.close_rounded,
                size: 48,
                color: isWinner ? const Color(0xFF00d4ff) : Colors.redAccent,
              ),
            ),

            // Title
            Text(
              'GAME OVER',
              style: TextStyle(
                fontFamily: 'Quantico',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 4,
                shadows: [
                  Shadow(
                    blurRadius: 20,
                    color: isWinner
                        ? const Color(0xFF00d4ff)
                        : Colors.redAccent,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
            ),

            Text(
              isWinner ? 'YOU WIN!' : 'YOU LOST',
              style: TextStyle(
                fontFamily: 'Quantico',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isWinner ? const Color(0xFF00d4ff) : Colors.redAccent,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ROUND $currentRound / $maxRounds',
              style: const TextStyle(
                fontFamily: 'Quantico',
                fontSize: 14,
                color: Colors.white70,
                letterSpacing: 1,
              ),
            ),
            if (isWinner)
              Text(
                'SCORE: +$score',
                style: const TextStyle(
                  fontFamily: 'Quantico',
                  fontSize: 14,
                  color: Color(0xFFffd700),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onNewGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                    ),
                    child: const Text(
                      'MAIN MENU',
                      style: TextStyle(
                        fontFamily: 'Quantico',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onTryAgain,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isWinner
                          ? const Color(0xFF00d4ff)
                          : Colors.redAccent,
                      foregroundColor: const Color(0xFF0f3460),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                    ),
                    child: Text(
                      currentRound >= maxRounds ? 'FINISH' : 'NEXT ROUND',
                      style: TextStyle(
                        fontFamily: 'Quantico',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
