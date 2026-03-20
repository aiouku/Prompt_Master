# プロンプトマスター

**チーム: LITtleMonsters**

AIへの指示（プロンプト）を書いてHTMLインターフェースを生成する、プロンプトエンジニアリング学習ゲームです。

---

## 概要
このゲームはプロンプトの書き方がわからない中高生に向けて、効果的なプロンプトの書き方を楽しみながら学ぶことができるゲームです。お題のプロダクトを再現するようなプロンプトを書き、AIがどれだけそのプロダクトを忠実に再現できるかをスコアで競います。
また、プロンプトに対するフィードバックも行い、もう1度プロンプトを書く機会を与えることでアウトプットを促します。これらを通じて中高生はプロンプトの書き方を着実に学ぶことができます。

## テーマ

中高生がワクワクして学べるような、サイバーパンク系のかっこいいUIデザインです。

---

## 主な機能

- **3段階の難易度** — カンタン / フツウ / ムズカシイ でお題のプロダクトが変わる
- **120秒タイマー** — 制限時間内にプロンプトを完成させる
- **ヒントシステム** — 1回のゲームにつき最大3回まで使用可能
- **AIスコアリング** — 生成されたプロダクトの品質とプロンプトの具体性を0〜100点で評価
- **リトライ機能** — 2回挑戦してスコアを改善できる
- **ランキング** — 全ユーザーのスコアを難易度別に表示
- **キロク** — 過去の挑戦結果を振り返れる

---

## 技術スタック

| カテゴリ | 技術 |
|----------|------|
| フレームワーク | Flutter (Dart) |
| AI | Google Gemini 2.5 Flash / Gemini 3 Flash Preview |
| 認証 | Firebase Authentication |
| データベース | Cloud Firestore |
| ホスティング | Firebase Hosting |
| フォント | Google Fonts (DotGothic16) |

---

## セットアップ

### 必要なもの

- Flutter SDK ^3.11.1
- Dart SDK
- Firebase プロジェクト
- Google Gemini API キー

### 手順

1. リポジトリをクローン

```bash
git clone <repository-url>
cd little_monsters
```

2. 依存関係をインストール

```bash
flutter pub get
```

3. `.env` ファイルをプロジェクトルートに作成

```env
GEMINI_API_KEY=your_gemini_api_key_here
```

4. Firebase の設定

```bash
flutterfire configure
```

5. アプリを起動

```bash
flutter run
```

---

## ビルド & デプロイ

### Webビルド

```bash
flutter build web
```

### Firebase Hosting へデプロイ

```bash
firebase deploy --only hosting
```

---

## ゲームの流れ

1. ユーザー登録 / ログイン
2. 難易度を選択（カンタン / フツウ / ムズカシイ）
3. お題のプロダクトを確認
4. 120秒以内にプロンプトを入力
5. Gemini AIがプロダクトを生成
6. AIがスコア（0〜100点）とフィードバックを提示
7. リトライしてスコアを改善、またはランキングへ投稿

---

## スコアリング基準

| 項目 | 配点 |
|------|------|
| レイアウトの再現度 | 25点 |
| デザイン・見た目 | 25点 |
| コンテンツの正確さ | 25点 |
| プロンプトの具体性 | 25点 |

---

## プロジェクト構成

```
lib/
├── main.dart
├── theme.dart
├── screens/
│   ├── login_screen.dart
│   ├── top_screen.dart
│   ├── level_select_screen.dart
│   ├── play_screen.dart
│   ├── result_screen.dart
│   ├── final_result_screen.dart
│   ├── hint_screen.dart
│   ├── ranking_screen.dart
│   ├── history_screen.dart
│   ├── history_detail_screen.dart
│   └── rules_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   ├── game_history_service.dart
│   ├── gemini_service.dart
│   └── scoring_service.dart
└── widgets/
    └── html_preview.dart
```

---

## チーム

**LITtleMonsters** — ハッカソンプロジェクト
