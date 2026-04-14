import 'package:flutter/material.dart';

class LeaderboardWidget extends StatelessWidget {
  const LeaderboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final leaderboardData = [
      {'rank': 1, 'name': 'CryptoKing', 'score': 15420, 'change': 'up'},
      {'rank': 2, 'name': 'InvestPro', 'score': 14850, 'change': 'up'},
      {'rank': 3, 'name': 'GameMaster', 'score': 14200, 'change': 'down'},
      {'rank': 4, 'name': 'You', 'score': 12500, 'change': 'up'},
      {'rank': 5, 'name': 'DinarHunter', 'score': 11800, 'change': 'same'},
      {'rank': 6, 'name': 'QuickTrader', 'score': 10500, 'change': 'up'},
      {'rank': 7, 'name': 'SmartInvest', 'score': 9800, 'change': 'down'},
      {'rank': 8, 'name': 'LuckyPlayer', 'score': 9200, 'change': 'up'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Top Players',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[600],
                  ),
                ),
                Text(
                  'Season 5',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.purple[600],
                  ),
                ),
              ],
            ),
          ),
          ...leaderboardData.asMap().entries.map((entry) {
            final player = entry.value;
            final isCurrentUser = player['name'] == 'You';
            
            return Container(
              decoration: BoxDecoration(
                color: isCurrentUser ? Colors.purple[50] : Colors.transparent,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey[200]!,
                    width: 0.5,
                  ),
                ),
              ),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getRankColor(player['rank'] as int),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      '${player['rank']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                title: Row(
                  children: [
                    Text(
                      player['name'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isCurrentUser ? Colors.purple[600] : Colors.black87,
                      ),
                    ),
                    if (isCurrentUser)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.purple[600],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'YOU',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${player['score']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_getChangeIcon(player['change'] as String), size: 16),
                            const SizedBox(width: 2),
                            Text(
                              _getChangeText(player['change'] as String),
                              style: TextStyle(
                                fontSize: 10,
                                color: _getChangeColor(player['change'] as String),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey[400]!;
      case 3:
        return Colors.brown[400]!;
      default:
        return Colors.purple[400]!;
    }
  }

  IconData _getChangeIcon(String change) {
    switch (change) {
      case 'up':
        return Icons.arrow_upward;
      case 'down':
        return Icons.arrow_downward;
      default:
        return Icons.remove;
    }
  }

  Color _getChangeColor(String change) {
    switch (change) {
      case 'up':
        return Colors.green;
      case 'down':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getChangeText(String change) {
    switch (change) {
      case 'up':
        return '+2';
      case 'down':
        return '-1';
      default:
        return '0';
    }
  }
}
