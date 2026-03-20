import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';

// ── カラーシステム ──────────────────────────────────────────
const _bgColor     = Color(0xFF0A0F1D);
const _cardBg      = Color(0xFF080D1A);
const _colorCyan   = Color(0xFF00D4FF);
const _neonGold    = Color(0xFFFFCC00);
const _neonSilver  = Color(0xFFAEC6D4);
const _neonBronze  = Color(0xFFD4915A);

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
      case 3: return const Color(0xFFFF4455);
      default: return const Color(0xFFAA44FF);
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
      body: Stack(
        children: [
          // スキャンライン
          IgnorePointer(
            child: CustomPaint(
              painter: _ScanlinePainter(),
              size: Size.infinite,
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ヘッダー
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
                          child: const Icon(Icons.arrow_back, color: _colorCyan, size: 20),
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
                const Divider(color: Color(0xFF1A2540), thickness: 1),
                // タブ
                TabBar(
                  controller: _tabController,
                  tabs: _tabs.map((t) => Tab(text: t['label'] as String)).toList(),
                  labelStyle: GoogleFonts.dotGothic16(fontSize: 13),
                  unselectedLabelStyle: GoogleFonts.dotGothic16(fontSize: 13),
                  labelColor: _neonGold,
                  unselectedLabelColor: Colors.white30,
                  indicatorColor: _neonGold,
                  indicatorWeight: 2,
                  dividerColor: Colors.transparent,
                ),
                const Divider(color: Color(0xFF1A2540), height: 1, thickness: 1),
                // リスト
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
        ],
      ),
    );
  }
}

// ── スキャンライン ──────────────────────────────────────────
class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}


// ── ランキングリスト ──────────────────────────────────────────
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
          return Center(
            child: CircularProgressIndicator(
              color: _colorCyan,
              strokeWidth: 1.5,
            ),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('エラー: ${snapshot.error}',
                style: GoogleFonts.dotGothic16(color: Colors.red)),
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
            child: Text('まだランキングデータがありません',
                style: GoogleFonts.dotGothic16(color: Colors.white24)),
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

// ── ランキングタイル ──────────────────────────────────────────
class _RankingTile extends StatefulWidget {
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

  @override
  State<_RankingTile> createState() => _RankingTileState();
}

class _RankingTileState extends State<_RankingTile>
    with SingleTickerProviderStateMixin {
  // グリッチ用
  Timer? _glitchTimer;
  double _glitchX = 0;
  double _glitchY = 0;
  bool _glitching = false;

  // 1位ボーダーパルス
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    if (widget.rank == 1) {
      _pulseCtrl.repeat(reverse: true);
      _scheduleGlitch();
    }
  }

  void _scheduleGlitch() {
    final delay = Duration(milliseconds: 2500 + Random().nextInt(3000));
    _glitchTimer = Timer(delay, () {
      if (!mounted) return;
      setState(() {
        _glitching = true;
        _glitchX = (Random().nextDouble() - 0.5) * 5;
        _glitchY = (Random().nextDouble() - 0.5) * 2;
      });
      Timer(const Duration(milliseconds: 60), () {
        if (!mounted) return;
        setState(() {
          _glitchX = (Random().nextDouble() - 0.5) * 3;
          _glitchY = 0;
        });
        Timer(const Duration(milliseconds: 60), () {
          if (!mounted) return;
          setState(() => _glitching = false);
          _scheduleGlitch();
        });
      });
    });
  }

  Color get _borderColor {
    if (rank == 1) return _colorGold.withValues(alpha: 0.8);
    if (rank == 2) return _colorSilver.withValues(alpha: 0.6);
    if (rank == 3) return _colorBronze.withValues(alpha: 0.6);
    return Colors.white12;
  }

  @override
  void dispose() {
    _glitchTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  Color get _rankColor {
    switch (widget.rank) {
      case 1: return _neonGold;
      case 2: return _neonSilver;
      case 3: return _neonBronze;
      default: return _colorCyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTop3 = widget.rank <= 3;
    final verticalPad = isTop3 ? 16.0 : 12.0;

    return Padding(
      padding: EdgeInsets.only(bottom: isTop3 ? 16 : 8),
      child: widget.rank == 1
          ? AnimatedBuilder(
              animation: _pulseAnim,
              builder: (context2, child) => _buildCard(verticalPad),
            )
          : _buildCard(verticalPad),
    );
  }

  Widget _buildCard(double verticalPad) {
    final borderAlpha = widget.rank == 1 ? _pulseAnim.value : 0.7;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: verticalPad),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: widget.rank <= 3
              ? _rankColor.withValues(alpha: borderAlpha)
              : _colorCyan.withValues(alpha: 0.12),
          width: widget.rank <= 3 ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          _buildRankBadge(),
          const SizedBox(width: 16),
          Expanded(child: _buildName()),
          if (widget.levelLabel != null) ...[
            _buildLevelBadge(),
            const SizedBox(width: 12),
          ],
          _buildScore(),
        ],
      ),
    );
  }

  Widget _buildRankBadge() {
    if (widget.rank <= 3) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: _rankColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: _rankColor.withValues(alpha: 0.6), width: 1),
        ),
        child: Center(
          child: Text(
            '${widget.rank}',
            style: GoogleFonts.dotGothic16(
              fontSize: 18,
              color: _rankColor,
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: 36,
      child: Text(
        '${widget.rank}',
        textAlign: TextAlign.center,
        style: GoogleFonts.dotGothic16(
          fontSize: 13,
          color: Colors.white24,
        ),
      ),
    );
  }

  Widget _buildName() {
    final nameWidget = Text(
      widget.name,
      style: GoogleFonts.dotGothic16(
        fontSize: widget.rank <= 3 ? 15 : 13,
        color: widget.rank <= 3 ? Colors.white : Colors.white54,
      ),
      overflow: TextOverflow.ellipsis,
    );

    if (!_glitching) return nameWidget;

    return Stack(
      children: [
        Transform.translate(
          offset: Offset(_glitchX + 2, _glitchY),
          child: Text(
            widget.name,
            style: GoogleFonts.dotGothic16(
              fontSize: 15,
              color: const Color(0xFFFF2880).withValues(alpha: 0.6),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Transform.translate(
          offset: Offset(_glitchX - 2, _glitchY),
          child: Text(
            widget.name,
            style: GoogleFonts.dotGothic16(
              fontSize: 15,
              color: _colorCyan.withValues(alpha: 0.6),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        nameWidget,
      ],
    );
  }

  Widget _buildLevelBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: widget.levelColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.levelColor.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Text(
        widget.levelLabel!,
        style: GoogleFonts.dotGothic16(
          fontSize: 11,
          color: widget.levelColor,
        ),
      ),
    );
  }

  Widget _buildScore() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _colorCyan.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: _colorCyan.withValues(alpha: widget.rank <= 3 ? 0.6 : 0.25),
          width: 1,
        ),
      ),
      child: Text(
        '${widget.score} pt',
        style: GoogleFonts.dotGothic16(
          fontSize: widget.rank <= 3 ? 16 : 14,
          color: _colorCyan,
        ),
      ),
    );
  }
}
