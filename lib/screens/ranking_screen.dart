import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../theme.dart';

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
      case 1:
        return AppTheme.levelEasy;
      case 2:
        return AppTheme.levelNormal;
      case 3:
        return AppTheme.levelHard;
      default:
        return AppTheme.primaryPurple;
    }
  }

  String _levelLabel(dynamic level) {
    switch (level) {
      case 1:
        return 'かんたん';
      case 2:
        return 'ふつう';
      case 3:
        return 'むずかしい';
      default:
        return '?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ランキング'),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs
              .map((t) => Tab(text: t['label'] as String))
              .toList(),
          labelColor: AppTheme.rankingColor,
          unselectedLabelColor: AppTheme.textMedium,
          indicatorColor: AppTheme.rankingColor,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((t) {
          final level = t['level'] as int?;
          return _RankingList(
            stream: _firestoreService.getRankings(level: level),
            showLevel: level == null,
            levelLabel: (l) => _levelLabel(l),
            levelColor: _levelColor,
          );
        }).toList(),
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
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('エラー: ${snapshot.error}'));
        }
        final docs = [...(snapshot.data?.docs ?? [])]
          ..sort((a, b) {
            final aScore = (a.data() as Map<String, dynamic>)['score'] as int? ?? 0;
            final bScore = (b.data() as Map<String, dynamic>)['score'] as int? ?? 0;
            return bScore.compareTo(aScore);
          });
        final limited = docs.take(20).toList();
        if (limited.isEmpty) {
          return const Center(
            child: Text(
              'まだランキングデータがありません',
              style: TextStyle(color: AppTheme.textMedium),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
    if (rank == 1) return const Color(0xFFFFD700);
    if (rank == 2) return const Color(0xFFC0C0C0);
    if (rank == 3) return const Color(0xFFCD7F32);
    return AppTheme.textLight;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          SizedBox(
            width: 36,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: rank <= 3 ? 20 : 16,
                fontWeight: FontWeight.bold,
                color: _rankColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
          ),
          if (levelLabel != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: levelColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                levelLabel!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: levelColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Text(
            '$score pt',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: levelColor,
            ),
          ),
        ],
      ),
    );
  }
}
