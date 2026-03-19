import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Future<void> addRanking({
    required String name,
    required int score,
    required int level,
  }) async {
    await _db.collection('rankings').add({
      'name': name,
      'score': score,
      'level': level,
      'createdAt': FieldValue.serverTimestamp(),
    }).timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw Exception('接続タイムアウト。ネットワークを確認してください。'),
    );
  }

  Stream<QuerySnapshot> getRankings({int? level}) {
    if (level != null) {
      // level絞り込み時はwhereのみ（ソートはクライアント側で行う）
      return _db
          .collection('rankings')
          .where('level', isEqualTo: level)
          .snapshots();
    }
    return _db
        .collection('rankings')
        .orderBy('score', descending: true)
        .limit(20)
        .snapshots();
  }
}
