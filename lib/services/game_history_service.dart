import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GameHistoryData {
  final int level;
  final int attempts;
  final String firstPrompt;
  final int firstScore;
  final String firstFeedback;
  final List<String> firstGoodPoints;
  final List<String> firstImprovementPoints;
  final String? secondPrompt;
  final int? secondScore;
  final String? secondFeedback;
  final List<String>? secondGoodPoints;
  final List<String>? secondImprovementPoints;
  final int bestScore;
  final int? scoreDelta;
  final int hintsUsed;
  final Timestamp? createdAt;

  GameHistoryData({
    required this.level,
    required this.attempts,
    required this.firstPrompt,
    required this.firstScore,
    required this.firstFeedback,
    required this.firstGoodPoints,
    required this.firstImprovementPoints,
    this.secondPrompt,
    this.secondScore,
    this.secondFeedback,
    this.secondGoodPoints,
    this.secondImprovementPoints,
    required this.bestScore,
    this.scoreDelta,
    required this.hintsUsed,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'level': level,
      'attempts': attempts,
      'firstPrompt': firstPrompt,
      'firstScore': firstScore,
      'firstFeedback': firstFeedback,
      'firstGoodPoints': firstGoodPoints,
      'firstImprovementPoints': firstImprovementPoints,
      'secondPrompt': secondPrompt,
      'secondScore': secondScore,
      'secondFeedback': secondFeedback,
      'secondGoodPoints': secondGoodPoints,
      'secondImprovementPoints': secondImprovementPoints,
      'bestScore': bestScore,
      'scoreDelta': scoreDelta,
      'hintsUsed': hintsUsed,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory GameHistoryData.fromMap(Map<String, dynamic> map) {
    return GameHistoryData(
      level: map['level'] ?? 1,
      attempts: map['attempts'] ?? 1,
      firstPrompt: map['firstPrompt'] ?? '',
      firstScore: map['firstScore'] ?? 0,
      firstFeedback: map['firstFeedback'] ?? '',
      firstGoodPoints: List<String>.from(map['firstGoodPoints'] ?? []),
      firstImprovementPoints: List<String>.from(map['firstImprovementPoints'] ?? []),
      secondPrompt: map['secondPrompt'],
      secondScore: map['secondScore'],
      secondFeedback: map['secondFeedback'],
      secondGoodPoints: map['secondGoodPoints'] != null
          ? List<String>.from(map['secondGoodPoints'])
          : null,
      secondImprovementPoints: map['secondImprovementPoints'] != null
          ? List<String>.from(map['secondImprovementPoints'])
          : null,
      bestScore: map['bestScore'] ?? 0,
      scoreDelta: map['scoreDelta'],
      hintsUsed: map['hintsUsed'] ?? 0,
      createdAt: map['createdAt'],
    );
  }
}

class GameHistoryService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> saveGameHistory(GameHistoryData data) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('gameHistory')
        .add(data.toMap());
  }

  Stream<QuerySnapshot> getGameHistory() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('gameHistory')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }
}
