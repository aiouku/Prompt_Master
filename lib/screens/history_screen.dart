import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';
import '../services/game_history_service.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  HistoryScreen({super.key});

  final _historyService = GameHistoryService();

  String _levelLabel(int level) {
    switch (level) {
      case 1:
        return 'Lv.1';
      case 2:
        return 'Lv.2';
      case 3:
        return 'Lv.3';
      default:
        return 'Lv.$level';
    }
  }

  Color _levelColor(int level) {
    switch (level) {
      case 1:
        return AppTheme.levelEasy;
      case 2:
        return AppTheme.levelNormal;
      case 3:
        return AppTheme.levelHard;
      default:
        return AppTheme.textMedium;
    }
  }

  Color _scoreColor(int score) {
    if (score >= 80) return AppTheme.levelEasy;
    if (score >= 50) return AppTheme.levelNormal;
    return AppTheme.levelHard;
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final dt = timestamp.toDate();
    return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('学習きろく'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _historyService.getGameHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'まだプレイ記録がありません',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ゲームをプレイすると記録が表示されます',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final data = GameHistoryData.fromMap(
                  docs[index].data() as Map<String, dynamic>);
              return _buildHistoryCard(context, data);
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, GameHistoryData data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HistoryDetailScreen(data: data),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // レベルバッジ
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _levelColor(data.level).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  _levelLabel(data.level),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _levelColor(data.level),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // 情報
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'ベストスコア: ${data.bestScore}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _scoreColor(data.bestScore),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${data.attempts}回挑戦',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (data.scoreDelta != null) ...[
                        Icon(
                          data.scoreDelta! >= 0
                              ? Icons.trending_up_rounded
                              : Icons.trending_down_rounded,
                          size: 14,
                          color: data.scoreDelta! >= 0
                              ? AppTheme.levelEasy
                              : AppTheme.levelHard,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          data.scoreDelta! >= 0
                              ? '+${data.scoreDelta}'
                              : '${data.scoreDelta}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: data.scoreDelta! >= 0
                                ? AppTheme.levelEasy
                                : AppTheme.levelHard,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Text(
                        _formatDate(data.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppTheme.textLight),
          ],
        ),
      ),
    );
  }
}
