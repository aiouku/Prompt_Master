import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/game_history_service.dart';
import 'history_detail_screen.dart';

const _bgColor = Color(0xFF0A0A1A);
const _cardBg = Color(0xFF0F0F2A);
const _colorCyan = Color(0xFF00BFFF);
const _colorPurple = Color(0xFFAA44FF);

class HistoryScreen extends StatelessWidget {
  HistoryScreen({super.key});

  final _historyService = GameHistoryService();

  String _levelLabel(int level) {
    switch (level) {
      case 1:
        return 'かんたん';
      case 2:
        return 'ふつう';
      case 3:
        return 'むずかしい';
      default:
        return 'Lv.$level';
    }
  }

  Color _levelColor(int level) {
    switch (level) {
      case 1:
        return const Color(0xFF00FF9F);
      case 2:
        return _colorCyan;
      case 3:
        return const Color(0xFFFF4444);
      default:
        return _colorPurple;
    }
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final dt = timestamp.toDate();
    return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── ヘッダー ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: _colorCyan, width: 1.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: _colorCyan,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'キロク',
                    style: GoogleFonts.dotGothic16(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF2A2A4A), thickness: 1),
            // ── リスト ──
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _historyService.getGameHistory(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: _colorCyan),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.history, size: 64, color: Colors.white24),
                          const SizedBox(height: 16),
                          Text(
                            'まだプレイ記録がありません',
                            style: GoogleFonts.dotGothic16(
                              fontSize: 16,
                              color: Colors.white54,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ゲームをプレイすると記録が表示されます',
                            style: GoogleFonts.dotGothic16(
                              fontSize: 13,
                              color: Colors.white38,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = GameHistoryData.fromMap(
                            docs[index].data() as Map<String, dynamic>,
                          );
                          return _buildHistoryCard(context, data);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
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
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            // レベルバッジ
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _levelColor(data.level).withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _levelLabel(data.level),
                style: GoogleFonts.dotGothic16(
                  fontSize: 11,
                  color: _levelColor(data.level),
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
                        '${data.bestScore} pt',
                        style: GoogleFonts.dotGothic16(
                          fontSize: 16,
                          color: _colorCyan,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (data.scoreDelta != null) ...[
                        Icon(
                          data.scoreDelta! >= 0
                              ? Icons.trending_up_rounded
                              : Icons.trending_down_rounded,
                          size: 14,
                          color: data.scoreDelta! >= 0
                              ? const Color(0xFF00FF9F)
                              : const Color(0xFFFF4444),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          data.scoreDelta! >= 0
                              ? '+${data.scoreDelta}'
                              : '${data.scoreDelta}',
                          style: GoogleFonts.dotGothic16(
                            fontSize: 12,
                            color: data.scoreDelta! >= 0
                                ? const Color(0xFF00FF9F)
                                : const Color(0xFFFF4444),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${data.attempts}回挑戦',
                        style: GoogleFonts.dotGothic16(
                          fontSize: 11,
                          color: Colors.white38,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _formatDate(data.createdAt),
                        style: GoogleFonts.dotGothic16(
                          fontSize: 12,
                          color: Colors.white38,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}
