import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// ユーザー名を合成メールアドレスに変換
  String _toEmail(String username) => '${username.trim().toLowerCase()}@littlemonsters.app';

  /// 新規登録
  Future<String?> register(String username, String password) async {
    if (username.trim().isEmpty) return 'ユーザー名を入力してください';
    if (password.length < 6) return 'パスワードは6文字以上で入力してください';

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _toEmail(username),
        password: password,
      );
      await credential.user?.updateDisplayName(username.trim());
      return null; // 成功
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'このユーザー名は既に使われています';
        case 'weak-password':
          return 'パスワードが弱すぎます。6文字以上で入力してください';
        case 'invalid-email':
          return 'ユーザー名に使用できない文字が含まれています';
        default:
          return '登録に失敗しました: ${e.message}';
      }
    } catch (e) {
      return '登録に失敗しました: $e';
    }
  }

  /// ログイン
  Future<String?> login(String username, String password) async {
    if (username.trim().isEmpty) return 'ユーザー名を入力してください';
    if (password.isEmpty) return 'パスワードを入力してください';

    try {
      await _auth.signInWithEmailAndPassword(
        email: _toEmail(username),
        password: password,
      );
      return null; // 成功
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'このユーザー名は登録されていません';
        case 'wrong-password':
        case 'invalid-credential':
          return 'パスワードが間違っています';
        default:
          return 'ログインに失敗しました: ${e.message}';
      }
    } catch (e) {
      return 'ログインに失敗しました: $e';
    }
  }

  /// ログアウト
  Future<void> logout() async {
    await _auth.signOut();
  }
}
