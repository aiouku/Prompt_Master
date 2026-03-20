import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';

const _bgColor = Color(0xFF0A0A1A);
const _cardBg = Color(0xFF0F0F2A);
const _colorCyan = Color(0xFF00BFFF);
const _colorGold = Color(0xFFFFB300);
const _colorSilver = Color(0xFF8899AA);
const _colorBronze = Color(0xFFFF6B00);
const _colorPurple = Color(0xFFAA44FF);

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _firestoreService = FirestoreService();

  static const _tabs = [
    {'label': '全体', 'level': null},
    {'label': 'かんたん', 'level': 1},
    {'label': 'ふつう', 'level': 2},
    {'label': 'むずかしい', 'level': 3},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _levelColor(int? level) {
    switch (level) {
      case 1: return const Color(0xFF00FF9F);
      case 2: return _colorCyan;
      case 3: return const Color(0xFFFF4444);
      default: return _colorPurple;
    }
  }

  String _levelLabel(dynamic level) {
    switch (level) {
      case 1: return 'かんたん';
      case 2: return 'ふつう';
      case 3: return 'むずかしい';
      default: return '?';
    }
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
                    'ランキング',
                    style: GoogleFonts.dotGothic16(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF2A2A4A), thickness: 1),
            // ── タブ ──
            TabBar(
              controller: _tabController,
              tabs: _tabs.map((t) => Tab(text: t['label'] as String)).toList(),
              labelStyle: GoogleFonts.dotGothic16(fontSize: 13),
              unselectedLabelStyle: GoogleFonts.dotGothic16(fontSize: 13),
              labelColor: _colorGold,
              unselectedLabelColor: Colors.white38,
              indicatorColor: _colorGold,
              indicatorWeight: 2,
              dividerColor: Colors.transparent,
            ),
            const Divider(color: Color(0xFF2A2A4A), height: 1, thickness: 1),
            // ── リスト ──
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: _tabs.map((t) {
                  final level = t['level'] as int?;
                  return _RankingList(
                    stream: _firestoreService.getRankings(level: level),
                    showLevel: level == null,
                    levelLabel: _levelLabel,
                    levelColor: _levelColor,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankingList extends StatelessWidget {
  final Stream<QuerySnapshot> stream;
  final bool showLevel;
  final String Function(dynamic) levelLabel;
  final Color Function(int?) levelColor;

  const _RankingList({
    required this.stream,
    required this.showLevel,
    required this.levelLabel,
    required this.levelColor,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _colorCyan));
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'エラー: ${snapshot.error}',
              style: GoogleFonts.dotGothic16(color: Colors.red),
            ),
          );
        }
        final docs = [...(snapshot.data?.docs ?? [])]
          ..sort((a, b) {
            final aScore = (a.data() as Map<String, dynamic>)['score'] as int? ?? 0;
            final bScore = (b.data() as Map<String, dynamic>)['score'] as int? ?? 0;
            return bScore.compareTo(aScore);
          });
        final limited = docs.take(20).toList();
        if (limited.isEmpty) {
          return Center(
            child: Text(
              'まだランキングデータがありません',
              style: GoogleFonts.dotGothic16(color: Colors.white38),
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: limited.length,
              itemBuilder: (context, index) {
                final data = limited[index].data() as Map<String, dynamic>;
                final name = data['name'] as String? ?? '—';
                final score = data['score'] as int? ?? 0;
                final level = data['level'] as int?;
                final rank = index + 1;
                return _RankingTile(
                  rank: rank,
                  name: name,
                  score: score,
                  levelLabel: showLevel ? levelLabel(level) : null,
                  levelColor: levelColor(level),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _RankingTile extends StatelessWidget {
  final int rank;
  final String name;
  final int score;
  final String? levelLabel;
  final Color levelColor;

  const _RankingTile({
    required this.rank,
    required this.name,
    required this.score,
    required this.levelLabel,
    required this.levelColor,
  });

  Color get _rankColor {
    if (rank == 1) return _colorGold;
    if (rank == 2) return _colorSilver;
    if (rank == 3) return _colorBronze;
    return Colors.white24;
  }

  Color get _borderColor {
    if (rank == 1) return _colorGold.withValues(alpha: 0.8);
    if (rank == 2) return _colorSilver.withValues(alpha: 0.6);
    if (rank == 3) return _colorBronze.withValues(alpha: 0.6);
    return Colors.white12;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor, width: rank <= 3 ? 1.5 : 1),
      ),
      child: Row(
        children: [
          // ランク番号
          SizedBox(
            width: 32,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: GoogleFonts.dotGothic16(
                fontSize: rank <= 3 ? 22 : 16,
                color: _rankColor,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // アバター
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _bgColor,
              border: Border.all(
                color: rank <= 3 ? _rankColor.withValues(alpha: 0.6) : Colors.white12,
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.person,
              size: 22,
              color: rank <= 3 ? _rankColor.withValues(alpha: 0.8) : Colors.white24,
            ),
          ),
          const SizedBox(width: 14),
          // 名前
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.dotGothic16(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ),
          // レベルバッジ
          if (levelLabel != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: levelColor.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                levelLabel!,
                style: GoogleFonts.dotGothic16(
                  fontSize: 11,
                  color: levelColor,
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
          // スコア
          Text(
            '$score pt',
            style: GoogleFonts.dotGothic16(
              fontSize: 16,
              color: _colorCyan,
            ),
          ),
        ],
      ),
    );
  }
}
