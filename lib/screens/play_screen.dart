import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import 'result_screen.dart';
import 'final_result_screen.dart';
import '../widgets/html_preview.dart';
import '../services/gemini_service.dart';
import '../services/scoring_service.dart';

class PlayScreen extends StatefulWidget {
  final int level;
  final int attempt;
  final String? firstPrompt;
  final int? firstScore;
  final String? firstFeedback;
  final List<String>? firstGoodPoints;
  final List<String>? firstImprovementPoints;
  final int? firstHintsUsed;

  const PlayScreen({
    super.key,
    required this.level,
    this.attempt = 1,
    this.firstPrompt,
    this.firstScore,
    this.firstFeedback,
    this.firstGoodPoints,
    this.firstImprovementPoints,
    this.firstHintsUsed,
  });

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  final TextEditingController _promptController = TextEditingController();
  // int _currentRound = 1;
  // final int _totalRounds = 5;
  int _hintsUsed = 0;
  final int _maxHints = 3;
  bool _showHint = false;
  bool _hasSubmitted = false;
  bool _isLoading = false;
  bool _isScoring = false;
  int _currentScore = 0;
  final GeminiService _geminiService = GeminiService();
  final ScoringService _scoringService = ScoringService();
  ScoringResult? _scoringResult;
  double _progressPercent = 0.0;
  Timer? _progressTimer;
  int _activePreviewIndex = 0; // 0: 目標, 1: あなた

  bool _isDialogOpen = false;
  String? _errorMessage;

  // カウントダウンタイマー
  static const int _totalSeconds = 120;
  int _remainingSeconds = _totalSeconds;
  Timer? _countdownTimer;

  // ── HTMLコンテンツ（サンプル） ──
  late String _targetHtml;
  String _generatedHtml = '';

  @override
  void initState() {
    super.initState();
    _targetHtml = _getSampleHtml(widget.level);
    if (widget.attempt == 1) _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_hasSubmitted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          timer.cancel();
          _onTimeUp();
        }
      });
    });
  }

  void _onTimeUp() {
    if (!mounted || _hasSubmitted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('⏰ 時間切れ！'),
        content: const Text('制限時間120秒が経過しました。'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: Text('終了する', style: TextStyle(color: AppTheme.levelHard)),
          ),
        ],
      ),
    );
  }

  String _getSampleHtml(int level) {
    if (level == 3) {
      return '''
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>神経衰弱ゲーム</title>
    <style>
        :root {
            --primary-color: #4CAF50;
            --primary-dark: #388E3C;
            --bg-color: #f0f8ff;
            --card-bg: #fff;
            --card-back: #2196F3;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: var(--bg-color);
            display: flex;
            flex-direction: column;
            align-items: center;
            margin: 0;
            padding: 20px;
            position: relative;
            min-height: 100vh;
        }

        h1 {
            color: #333;
            margin-bottom: 10px;
        }

        .dashboard {
            display: flex;
            gap: 30px;
            font-size: 1.2rem;
            font-weight: bold;
            margin-bottom: 20px;
            background: white;
            padding: 15px 30px;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }

        /* --- ボタンのスタイルを立体的に修正 --- */
        button {
            padding: 12px 25px;
            font-size: 1.2rem;
            font-weight: bold;
            background-color: var(--primary-color);
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            box-shadow: 0 5px 0 var(--primary-dark);
            transition: all 0.1s ease;
            margin-bottom: 10px;
        }

        button:hover:not(:disabled) {
            background-color: #45a049;
        }

        button:active:not(:disabled) {
            transform: translateY(5px);
            box-shadow: 0 0 0 var(--primary-dark);
        }

        /* ボタンが無効化（ゲーム中）の時のスタイル */
        button:disabled {
            background-color: #ccc;
            color: #888;
            cursor: not-allowed;
            /* 押された状態のまま固定する */
            transform: translateY(5px);
            box-shadow: 0 0 0 transparent;
        }

        .board-container {
            position: relative;
            padding: 20px;
        }

        .board {
            display: grid;
            grid-template-columns: repeat(4, 80px);
            grid-gap: 15px;
            perspective: 1000px;
            pointer-events: none;
        }

        .card {
            width: 80px;
            height: 100px;
            position: relative;
            transform-style: preserve-3d;
            transition: transform 0.5s, opacity 0.5s;
            cursor: pointer;
        }

        .card.flipped {
            transform: rotateY(180deg);
        }

        .card.matched {
            opacity: 0;
            pointer-events: none;
        }

        .card-face {
            position: absolute;
            width: 100%;
            height: 100%;
            backface-visibility: hidden;
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 2.5rem;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
        }

        .card-back {
            background-color: var(--card-back);
            background-image: repeating-linear-gradient(
                45deg,
                transparent,
                transparent 10px,
                rgba(255,255,255,0.2) 10px,
                rgba(255,255,255,0.2) 20px
            );
        }

        .card-front {
            background-color: var(--card-bg);
            transform: rotateY(180deg);
        }

        .overlay {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background-color: rgba(255, 255, 255, 0.95);
            padding: 30px 20px;
            width: 80%;
            max-width: 400px;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
            text-align: center;
            z-index: 100;
            display: none;
        }

        .overlay h2 {
            font-size: 1.6rem;
            margin-top: 0;
            white-space: nowrap; 
        }

        .overlay p {
            font-size: 1.1rem;
            margin: 10px 0;
            color: #333;
        }

        .overlay .final-score {
            font-size: 2rem;
            font-weight: bold;
            color: #2196F3;
            margin: 15px 0;
        }

        .overlay.clear h2 {
            color: #4CAF50;
        }

        .overlay.time-up h2 {
            color: #d32f2f;
        }

    </style>
</head>
<body>

    <h1>神経衰弱ゲーム</h1>
    
    <div class="dashboard">
        <div>スコア: <span id="score">0</span></div>
        <div>残り時間: <span id="time">60</span>秒</div>
    </div>
    
    <button id="start-btn">ゲームスタート</button>

    <div class="board-container">
        <div id="overlay" class="overlay">
            <h2 id="message-title">🎉 ゲームクリア！ 🎉</h2>
            <div id="clear-details">
                <p>ペア揃い: <span id="base-score">0</span></p>
                <p>タイムボーナス (<span id="time-left-bonus">0</span>秒 × 10): +<span id="bonus-points">0</span></p>
            </div>
            <p>最終スコア</p>
            <p class="final-score" id="final-score">0</p>
            <p id="message-text">おめでとうございます！</p>
        </div>

        <div class="board" id="board"></div>
    </div>

    <script>
        const EMOJIS = ['🍎', '🍌', '🍇', '🍉', '🍓', '🍒', '🍍', '🥝'];
        const GAME_TIME = 60;
        const MATCH_POINTS = 10;
        const TIME_BONUS_FACTOR = 10;

        let cards = [];
        let flippedCards = [];
        let matchedPairs = 0;
        let score = 0;
        let timeLeft = GAME_TIME;
        let timerId = null;
        let isPlaying = false;

        const boardEl = document.getElementById('board');
        const scoreEl = document.getElementById('score');
        const timeEl = document.getElementById('time');
        const startBtn = document.getElementById('start-btn');
        
        const overlayEl = document.getElementById('overlay');
        const messageTitleEl = document.getElementById('message-title');
        const clearDetailsEl = document.getElementById('clear-details');
        const baseScoreEl = document.getElementById('base-score');
        const timeLeftBonusEl = document.getElementById('time-left-bonus');
        const bonusPointsEl = document.getElementById('bonus-points');
        const finalScoreEl = document.getElementById('final-score');
        const messageTextEl = document.getElementById('message-text');

        function initGame() {
            boardEl.innerHTML = '';
            flippedCards = [];
            matchedPairs = 0;
            score = 0;
            timeLeft = GAME_TIME;
            scoreEl.textContent = score;
            timeEl.textContent = timeLeft;
            
            overlayEl.style.display = 'none';
            overlayEl.classList.remove('clear', 'time-up');

            const deck = [...EMOJIS, ...EMOJIS];
            deck.sort(() => Math.random() - 0.5);

            deck.forEach((emoji, index) => {
                const cardEl = document.createElement('div');
                cardEl.classList.add('card');
                cardEl.dataset.emoji = emoji;
                cardEl.dataset.index = index;

                cardEl.innerHTML = `
                    <div class="card-face card-back"></div>
                    <div class="card-face card-front">\${emoji}</div>
                `;

                cardEl.addEventListener('click', () => flipCard(cardEl));
                boardEl.appendChild(cardEl);
            });
        }

        function flipCard(card) {
            if (!isPlaying || flippedCards.length >= 2 || card.classList.contains('flipped') || card.classList.contains('matched')) {
                return;
            }

            card.classList.add('flipped');
            flippedCards.push(card);

            if (flippedCards.length === 2) {
                checkMatch();
            }
        }

        function checkMatch() {
            const [card1, card2] = flippedCards;
            const match = card1.dataset.emoji === card2.dataset.emoji;

            if (match) {
                score += MATCH_POINTS;
                scoreEl.textContent = score;
                matchedPairs++;

                setTimeout(() => {
                    card1.classList.add('matched');
                    card2.classList.add('matched');
                    flippedCards = [];
                    
                    if (matchedPairs === EMOJIS.length) {
                        endGame(true);
                    }
                }, 500);
            } else {
                setTimeout(() => {
                    card1.classList.remove('flipped');
                    card2.classList.remove('flipped');
                    flippedCards = [];
                }, 1000);
            }
        }

        function startTimer() {
            clearInterval(timerId);
            timerId = setInterval(() => {
                timeLeft--;
                timeEl.textContent = timeLeft;

                if (timeLeft <= 0) {
                    endGame(false);
                }
            }, 1000);
        }

        function endGame(isClear) {
            isPlaying = false;
            clearInterval(timerId);
            boardEl.style.pointerEvents = 'none';
            startBtn.disabled = false;
            startBtn.textContent = 'もう一度プレイ';

            if (isClear) {
                const timeBonus = timeLeft * TIME_BONUS_FACTOR;
                const totalScore = score + timeBonus;
                
                messageTitleEl.textContent = '🎉 ゲームクリア！ 🎉';
                clearDetailsEl.style.display = 'block';
                baseScoreEl.textContent = score;
                timeLeftBonusEl.textContent = timeLeft;
                bonusPointsEl.textContent = timeBonus;
                finalScoreEl.textContent = totalScore;
                messageTextEl.textContent = 'おめでとうございます！👏';
                overlayEl.classList.add('clear');
                
                scoreEl.textContent = totalScore;
            } else {
                messageTitleEl.textContent = '⏰ タイムアップ！';
                clearDetailsEl.style.display = 'none';
                finalScoreEl.textContent = score;
                messageTextEl.textContent = 'ゲームオーバー... 次回はもっと速く！';
                overlayEl.classList.add('time-up');
            }
            
            overlayEl.style.display = 'block';
        }

        startBtn.addEventListener('click', () => {
            initGame();
            isPlaying = true;
            boardEl.style.pointerEvents = 'auto';
            startBtn.disabled = true;
            startTimer();
        });

        initGame();
    </script>
</body>
</html>
''';
    }

    if (level == 2) {
      return '''
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>シンプルなToDoリスト</title>
    <style>
        /* CSS: 全体のデザインとレイアウト */
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f7f6;
            display: flex;
            justify-content: center;
            padding-top: 50px;
            padding-bottom: 50px;
            margin: 0;
        }

        .container {
            background-color: #ffffff;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            width: 100%;
            max-width: 400px;
        }

        h1 {
            text-align: center;
            color: #333;
            margin-top: 0;
            margin-bottom: 20px;
        }

        .input-group {
            display: flex;
            margin-bottom: 20px;
        }

        #taskInput {
            flex-grow: 1;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 6px 0 0 6px;
            font-size: 16px;
            outline: none;
            transition: border-color 0.3s;
        }

        #taskInput:focus {
            border-color: #007bff;
        }

        #addButton {
            padding: 12px 20px;
            background-color: #007bff;
            color: white;
            border: none;
            border-radius: 0 6px 6px 0;
            cursor: pointer;
            font-size: 16px;
            font-weight: bold;
            transition: background-color 0.2s;
        }

        #addButton:hover {
            background-color: #0056b3;
        }

        ul {
            list-style-type: none;
            padding: 0;
            margin: 0;
        }

        li {
            display: flex;
            align-items: center;
            padding: 12px;
            background-color: #fdfdfd;
            border: 1px solid #eee;
            margin-bottom: 8px;
            border-radius: 6px;
            transition: background-color 0.2s;
        }

        li:hover {
            background-color: #f9f9f9;
        }

        .task-text {
            flex-grow: 1;
            margin-left: 12px;
            margin-right: 12px;
            word-break: break-all;
            transition: color 0.3s;
        }

        /* 完了したタスクのスタイル */
        .completed .task-text {
            text-decoration: line-through;
            color: #aaa;
        }

        .delete-btn {
            background-color: #ff4d4f;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            transition: background-color 0.2s;
        }

        .delete-btn:hover {
            background-color: #d9363e;
        }

        input[type="checkbox"] {
            cursor: pointer;
            width: 18px;
            height: 18px;
            accent-color: #007bff;
        }
    </style>
</head>
<body>

<div class="container">
    <h1>ToDoリスト</h1>
    <div class="input-group">
        <input type="text" id="taskInput" placeholder="新しいタスクを入力...">
        <button id="addButton">追加</button>
    </div>
    <ul id="taskList"></ul>
</div>

<script>
    // JavaScript: タスクの追加・完了・削除の動作
    document.addEventListener('DOMContentLoaded', () => {
        const taskInput = document.getElementById('taskInput');
        const addButton = document.getElementById('addButton');
        const taskList = document.getElementById('taskList');

        // タスクを追加するメインの関数
        function addTask() {
            const taskText = taskInput.value.trim();
            
            // 入力が空の場合は処理を中断
            if (taskText === '') {
                return;
            }

            // リストの項目(li)を作成
            const li = document.createElement('li');

            // 完了チェックボックスを作成
            const checkbox = document.createElement('input');
            checkbox.type = 'checkbox';
            checkbox.addEventListener('change', function() {
                // チェック状態に応じてクラスを付け外し、CSSで取り消し線を適用
                if (this.checked) {
                    li.classList.add('completed');
                } else {
                    li.classList.remove('completed');
                }
            });

            // タスクのテキスト部分を作成
            const span = document.createElement('span');
            span.className = 'task-text';
            span.textContent = taskText;

            // 削除ボタンを作成
            const deleteBtn = document.createElement('button');
            deleteBtn.className = 'delete-btn';
            deleteBtn.textContent = '削除';
            deleteBtn.addEventListener('click', function() {
                // アニメーションなしで即座に削除
                li.remove();
            });

            // liの中にチェックボックス、テキスト、削除ボタンを順番に配置
            li.appendChild(checkbox);
            li.appendChild(span);
            li.appendChild(deleteBtn);

            // 完成したliをリスト(ul)に追加
            taskList.appendChild(li);

            // 入力欄を空にしてフォーカスを戻す
            taskInput.value = '';
            taskInput.focus();
        }

        // 「追加」ボタンがクリックされた時の処理
        addButton.addEventListener('click', addTask);

        // 入力欄でEnterキーが押された時の処理
        taskInput.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                addTask();
            }
        });
    });
</script>

</body>
</html>
''';
    }

    // レベル1: おみくじ
    return '''
<!doctype html>
<html lang="ja">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>おみくじ</title>
    <style>
      @import url('https://fonts.googleapis.com/css2?family=Noto+Serif+JP:wght@400;700;900&display=swap');

      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }

      body {
        min-height: 100vh;
        display: flex;
        justify-content: center;
        align-items: center;
        background-color: #f5f0e1;
        background-image:
          radial-gradient(ellipse at 20% 50%, rgba(210, 180, 140, 0.15) 0%, transparent 60%),
          radial-gradient(ellipse at 80% 50%, rgba(210, 180, 140, 0.15) 0%, transparent 60%);
        font-family: "Noto Serif JP", "Hiragino Mincho ProN", "Yu Mincho", serif;
        overflow: auto;
        position: relative;
      }

      /* 和紙テクスチャ風のオーバーレイ */
      body::before {
        content: "";
        position: fixed;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background-image: url("data:image/svg+xml,%3Csvg width='100' height='100' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.8' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100' height='100' filter='url(%23n)' opacity='0.03'/%3E%3C/svg%3E");
        pointer-events: none;
        z-index: 0;
      }

      .container {
        text-align: center;
        padding: 30px 40px 40px;
        position: relative;
        z-index: 1;
      }

      /* === タイトル === */
      h1 {
        font-size: 2.2rem;
        color: #4a2c0a;
        margin-bottom: 24px;
        font-weight: 900;
        letter-spacing: 0.15em;
        text-shadow: 1px 1px 0 rgba(212, 175, 55, 0.3);
      }

      /* === おみくじ筒 === */
      .omikuji-box {
        width: 120px;
        height: 180px;
        margin: 0 auto 24px;
        display: flex;
        justify-content: center;
        align-items: center;
        transition: transform 0.3s ease;
        cursor: default;
      }

      .cylinder-body {
        width: 100%;
        height: 100%;
        background: linear-gradient(135deg, #8B6914, #D4A017, #C4961A, #8B6914);
        border-radius: 12px 12px 6px 6px;
        position: relative;
        box-shadow:
          inset -6px 0 12px rgba(0, 0, 0, 0.2),
          inset 6px 0 12px rgba(255, 255, 255, 0.1),
          0 6px 20px rgba(0, 0, 0, 0.25);
        display: flex;
        justify-content: center;
        align-items: center;
        overflow: hidden;
      }

      /* 木目テクスチャ */
      .cylinder-body::before {
        content: "";
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background: repeating-linear-gradient(
          0deg,
          transparent,
          transparent 8px,
          rgba(101, 67, 33, 0.08) 8px,
          rgba(101, 67, 33, 0.08) 9px
        );
        border-radius: inherit;
      }

      /* 筒の上蓋 */
      .cylinder-body::after {
        content: "";
        position: absolute;
        top: 0;
        left: -2px;
        right: -2px;
        height: 18px;
        background: linear-gradient(to bottom, #5c3a0e, #8B6914);
        border-radius: 10px 10px 0 0;
        box-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
      }

      .cylinder-label {
        writing-mode: vertical-rl;
        font-size: 1.3rem;
        font-weight: 700;
        color: #fff;
        text-shadow: 1px 1px 2px rgba(0, 0, 0, 0.5);
        letter-spacing: 0.2em;
        position: relative;
        z-index: 1;
        margin-top: 10px;
      }

      .omikuji-box:hover {
        transform: scale(1.05);
      }

      .omikuji-box.shake {
        animation: shake 0.6s ease-in-out;
      }

      @keyframes shake {
        0%, 100% { transform: rotate(0deg) translateY(0); }
        10% { transform: rotate(12deg) translateY(-4px); }
        20% { transform: rotate(-12deg) translateY(-2px); }
        30% { transform: rotate(10deg) translateY(-6px); }
        40% { transform: rotate(-8deg) translateY(-3px); }
        50% { transform: rotate(6deg) translateY(-5px); }
        60% { transform: rotate(-5deg) translateY(-2px); }
        70% { transform: rotate(3deg) translateY(-3px); }
        80% { transform: rotate(-2deg) translateY(-1px); }
        90% { transform: rotate(1deg); }
      }

      /* === 短冊（結果表示） === */
      .tanzaku-wrapper {
        perspective: 600px;
        margin: 0 auto 16px;
      }

      .tanzaku {
        width: 120px;
        min-height: 80px;
        margin: 0 auto;
        background: linear-gradient(180deg, #fefcf3 0%, #f8f0dc 100%);
        border: 2px solid #d4af37;
        border-radius: 4px;
        padding: 16px 10px;
        position: relative;
        box-shadow:
          0 4px 12px rgba(0, 0, 0, 0.1),
          inset 0 0 20px rgba(212, 175, 55, 0.05);
        display: flex;
        justify-content: center;
        align-items: center;
      }

      /* 短冊の穴 */
      .tanzaku::before {
        content: "";
        position: absolute;
        top: 8px;
        left: 50%;
        transform: translateX(-50%);
        width: 8px;
        height: 8px;
        border-radius: 50%;
        border: 1px solid #d4af37;
        background: #f5f0e1;
      }

      /* 短冊の糸 */
      .tanzaku::after {
        content: "";
        position: absolute;
        top: 0;
        left: 50%;
        transform: translateX(-50%);
        width: 1px;
        height: 8px;
        background: #d4af37;
      }

      .result {
        font-size: 2.8rem;
        font-weight: 900;
        color: #4a2c0a;
        writing-mode: vertical-rl;
        letter-spacing: 0.1em;
      }

      /* 運勢別カラー */
      .result.daikichi { color: #b91c1c; }
      .result.kichi { color: #c2410c; }
      .result.chukichi { color: #b45309; }
      .result.shokichi { color: #15803d; }
      .result.suekichi { color: #1d4ed8; }
      .result.kyo { color: #6b7280; }
      .result.daikyo { color: #374151; }

      /* === メッセージ === */
      .message {
        color: #5c4a2a;
        font-size: 1rem;
        margin-bottom: 24px;
        min-height: 3em;
        line-height: 1.8;
        max-width: 300px;
        margin-left: auto;
        margin-right: auto;
      }

      /* === ボタン === */
      .draw-btn {
        padding: 14px 44px;
        font-size: 1.1rem;
        font-weight: 700;
        font-family: "Noto Serif JP", "Hiragino Mincho ProN", serif;
        color: #fff;
        background: linear-gradient(to bottom, #dc2626, #b91c1c);
        border: 2px solid #991b1b;
        border-radius: 6px;
        cursor: pointer;
        box-shadow: 0 4px 12px rgba(185, 28, 28, 0.3);
        transition: transform 0.2s ease, box-shadow 0.2s ease;
        letter-spacing: 0.15em;
        position: relative;
      }

      .draw-btn::before {
        content: "";
        position: absolute;
        top: 2px;
        left: 2px;
        right: 2px;
        height: 40%;
        background: linear-gradient(to bottom, rgba(255,255,255,0.15), transparent);
        border-radius: 4px 4px 50% 50%;
        pointer-events: none;
      }

      .draw-btn:hover {
        transform: translateY(-2px);
        box-shadow: 0 6px 18px rgba(185, 28, 28, 0.4);
      }

      .draw-btn:active {
        transform: translateY(0);
        box-shadow: 0 2px 8px rgba(185, 28, 28, 0.3);
      }

      .draw-btn:disabled {
        opacity: 0.5;
        cursor: not-allowed;
        transform: none;
      }

      /* === 和柄サイド装飾 === */
      .pattern-left,
      .pattern-right {
        position: fixed;
        top: 0;
        bottom: 0;
        width: 60px;
        z-index: 0;
        opacity: 0.06;
        pointer-events: none;
      }

      .pattern-left {
        left: 0;
        background-image: repeating-linear-gradient(
          60deg,
          #8B4513 0px,
          #8B4513 1px,
          transparent 1px,
          transparent 20px
        ),
        repeating-linear-gradient(
          -60deg,
          #8B4513 0px,
          #8B4513 1px,
          transparent 1px,
          transparent 20px
        ),
        repeating-linear-gradient(
          0deg,
          #8B4513 0px,
          #8B4513 1px,
          transparent 1px,
          transparent 20px
        );
      }

      .pattern-right {
        right: 0;
        background-image:
          radial-gradient(circle at 50% 100%, transparent 18px, #8B4513 18px, #8B4513 19px, transparent 19px),
          radial-gradient(circle at 50% 100%, transparent 12px, #8B4513 12px, #8B4513 13px, transparent 13px),
          radial-gradient(circle at 50% 100%, transparent 6px, #8B4513 6px, #8B4513 7px, transparent 7px);
        background-size: 40px 20px;
      }

      /* === レスポンシブ === */
      @media (max-width: 480px) {
        .container {
          padding: 20px;
        }

        .torii {
          width: 200px;
          height: 80px;
        }

        h1 {
          font-size: 1.8rem;
        }

        .omikuji-box {
          width: 100px;
          height: 150px;
        }

        .cylinder-label {
          font-size: 1.1rem;
        }

        .result {
          font-size: 2.2rem;
        }

        .pattern-left,
        .pattern-right {
          display: none;
        }
      }
    </style>
  </head>
  <body>
    <div class="container">
      <h1>おみくじ</h1>

      <!-- おみくじ筒 -->
      <div id="omikuji-box" class="omikuji-box">
        <div class="cylinder-body">
          <div class="cylinder-label">御神籤</div>
        </div>
      </div>

      <!-- 結果表示（短冊風） -->
      <div class="tanzaku-wrapper">
        <div class="tanzaku">
          <p id="result" class="result">？</p>
        </div>
      </div>

      <p id="message" class="message">ボタンを押しておみくじを引こう！</p>
      <button id="draw-btn" class="draw-btn">おみくじを引く</button>
    </div>

    <!-- 和柄の装飾 -->
    <div class="pattern-left"></div>
    <div class="pattern-right"></div>

    <script>
      const fortunes = [
        {
          result: "大吉",
          className: "daikichi",
          message: "最高の運勢！何をやってもうまくいく日です！",
          weight: 10,
        },
        {
          result: "吉",
          className: "kichi",
          message: "良い運勢です。積極的に行動しましょう！",
          weight: 20,
        },
        {
          result: "中吉",
          className: "chukichi",
          message: "まずまずの運勢。コツコツ頑張れば吉報あり。",
          weight: 25,
        },
        {
          result: "小吉",
          className: "shokichi",
          message: "小さな幸せが訪れます。見逃さないで！",
          weight: 20,
        },
        {
          result: "末吉",
          className: "suekichi",
          message: "今は静かに待つ時。やがて運が開けます。",
          weight: 15,
        },
        {
          result: "凶",
          className: "kyo",
          message: "慎重に過ごしましょう。無理は禁物です。",
          weight: 8,
        },
        {
          result: "大凶",
          className: "daikyo",
          message: "厄落としのチャンス！ここから上がるのみ！",
          weight: 2,
        },
      ];

      const resultEl = document.getElementById("result");
      const messageEl = document.getElementById("message");
      const drawBtn = document.getElementById("draw-btn");
      const box = document.getElementById("omikuji-box");

      function drawFortune() {
        const totalWeight = fortunes.reduce((sum, f) => sum + f.weight, 0);
        let random = Math.random() * totalWeight;

        for (const fortune of fortunes) {
          random -= fortune.weight;
          if (random <= 0) {
            return fortune;
          }
        }
        return fortunes[fortunes.length - 1];
      }

      drawBtn.addEventListener("click", () => {
        drawBtn.disabled = true;

        // Reset
        resultEl.className = "result";
        resultEl.textContent = "？";
        messageEl.textContent = "おみくじを振っています...";

        // Shake animation
        box.classList.remove("shake");
        void box.offsetWidth; // reflow to restart animation
        box.classList.add("shake");

        setTimeout(() => {
          const fortune = drawFortune();
          resultEl.textContent = fortune.result;
          resultEl.className = "result " + fortune.className;
          messageEl.textContent = fortune.message;
          drawBtn.disabled = false;
        }, 700);
      });
    </script>
  </body>
</html>
''';
  }

  // ── ヒントテキスト ──
  List<String> get _hintTexts {
    if (widget.level == 1) {
      return [
        'ヒント1: おみくじを引いた後は何が表示されている？？',
        'ヒント2: おみくじの見た目に見た目に触れてみよう。',
        'ヒント3: おみくじの細かい挙動を確認して書き出してみよう。',
      ];
    } else if (widget.level == 2) {
      return [
        'ヒント1: 最初に表示される基本的な要素を考えよう。',
        'ヒント2: タスクを追加した後どんな動きになるかな？',
        'ヒント3: リストにある細かい機能は何かな？',
      ];
    } else {
      return [
        'ヒント1: このゲームの全体像は何かな？ゲームスタートして実際にやってみよう。',
        'ヒント2: カードの枚数や並べ方はどうなっている？',
        'ヒント3: 神経衰弱のロジックを言語化しよう。',
      ];
    }
  }

  String get _levelLabel {
    switch (widget.level) {
      case 1:
        return 'かんたん';
      case 2:
        return 'ふつう';
      case 3:
        return 'むずかしい';
      default:
        return '';
    }
  }

  Color get _levelColor {
    switch (widget.level) {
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

  void _startProgressTimer() {
    _progressPercent = 0.0;
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      setState(() {
        if (_progressPercent < 70) {
          _progressPercent += 3.0;
        } else if (_progressPercent < 90) {
          _progressPercent += 1.0;
        } else if (_progressPercent < 95) {
          _progressPercent += 0.3;
        }
        // 95%で停止して完了を待つ
      });
    });
  }

  void _stopProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = null;
    setState(() {
      _progressPercent = 100.0;
    });
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _countdownTimer?.cancel();
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('レベル ${widget.level}'),
        leading: IconButton(
          icon: const Icon(Icons.close, size: 22),
          onPressed: () => _showExitDialog(context),
        ),
        actions: [
          _buildTimerBadge(),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _levelColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _levelLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _levelColor,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── ラウンド進捗 ──
          // Padding(
          //   padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          //   child: _buildRoundProgress(),
          // ),
          const SizedBox(height: 16),
          // ── メインコンテンツ（プレビュー2分割） ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildMainContent(),
                  if (_hasSubmitted) _buildSubmitResultArea(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // ── ヒント表示エリア ──
          if (_showHint) ...[_buildHintDisplay(), const SizedBox(height: 12)],
          // ── 下部入力エリア ──
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ── ラウンド進捗バー ──
  // Widget _buildRoundProgress() {
  //   final progress = _currentRound / _totalRounds;
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(
  //             'Round $_currentRound / $_totalRounds',
  //             style: const TextStyle(
  //               fontSize: 14,
  //               fontWeight: FontWeight.w600,
  //               color: AppTheme.textDark,
  //             ),
  //           ),
  //           Row(
  //             children: [
  //               Icon(Icons.timer_outlined, size: 18, color: AppTheme.textMedium),
  //               const SizedBox(width: 4),
  //               Text(
  //                 '0:30',
  //                 style: TextStyle(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: AppTheme.textMedium,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 8),
  //       ClipRRect(
  //         borderRadius: BorderRadius.circular(8),
  //         child: LinearProgressIndicator(
  //           value: progress,
  //           minHeight: 6,
  //           backgroundColor: Colors.grey.shade200,
  //           valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryPurple),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // ── メインコンテンツ: 左右2分割プレビュー ──
  Widget _buildMainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        final children = [
          // 左: 目標プロダクトプレビュー
          _buildPreviewPanel(
            title: '目標プロダクト',
            icon: Icons.flag_outlined,
            color: AppTheme.primaryPurple,
            child: _buildTargetPreview(),
          ),
          if (isWide) const SizedBox(width: 16) else const SizedBox(height: 16),
          // 右: 生成されたプロダクトプレビュー
          _buildPreviewPanel(
            title: 'あなたのプロダクト',
            icon: Icons.auto_awesome,
            color: _hasSubmitted ? AppTheme.levelEasy : AppTheme.textLight,
            child: _buildGeneratedPreview(),
          ),
        ];

        if (isWide) {
          return Center(
            child: SizedBox(
              height: 600, // 横並びの時は高さを固定
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 500 / 600,
                      child: children[0],
                    ),
                  ),
                  children[1], // SizedBox
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 500 / 600,
                      child: children[2],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          // モバイル表示: 切り替えスイッチを導入
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment<int>(
                      value: 0,
                      label: Text('目標'),
                      icon: Icon(Icons.flag_outlined, size: 18),
                    ),
                    ButtonSegment<int>(
                      value: 1,
                      label: Text('あなたのプロダクト'),
                      icon: Icon(Icons.auto_awesome, size: 18),
                    ),
                  ],
                  selected: {_activePreviewIndex},
                  onSelectionChanged: (Set<int> newSelection) {
                    setState(() {
                      _activePreviewIndex = newSelection.first;
                    });
                  },
                ),
              ),
              AspectRatio(
                aspectRatio: 500 / 550,
                child: _activePreviewIndex == 0 ? children[0] : children[2],
              ),
            ],
          );
        }
      },
    );
  }

  // ── プレビューパネル共通 ──
  Widget _buildPreviewPanel({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // パネルヘッダー
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // パネルコンテンツ
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  // ── 目標プロダクトプレビュー ──
  Widget _buildTargetPreview() {
    return HtmlPreview(
      htmlContent: _targetHtml,
      viewId: 'target_preview_${widget.level}',
      interactive: !_isDialogOpen,
    );
  }

  // ── 生成プロダクトプレビュー ──
  Widget _buildGeneratedPreview() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppTheme.primaryPurple),
            const SizedBox(height: 16),
            Text(
              'Geminiが生成中... ${_progressPercent.toInt()}%',
              style: const TextStyle(fontSize: 13, color: AppTheme.textMedium),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 40, color: Colors.red.shade400),
            const SizedBox(height: 12),
            const Text(
              '生成に失敗しました',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(
                _errorMessage!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red.shade700,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'プロンプトを修正して再送信してください',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    if (_hasSubmitted) {
      return HtmlPreview(
        htmlContent: _generatedHtml,
        viewId: 'generated_preview_${widget.level}',
        interactive: !_isDialogOpen,
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.arrow_downward_rounded,
              size: 32,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 8),
            Text(
              'プロンプトを送信すると\nここに結果が表示されます',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ── 送信後スコア表示・ボタンエリア ──
  Widget _buildSubmitResultArea() {
    return Column(
      children: [
        const SizedBox(height: 32),
        // スコア表示
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.surfaceWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.levelEasy.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.levelEasy.withValues(alpha: 0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                '一致スコア',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.levelEasy,
                ),
              ),
              const SizedBox(height: 8),
              if (_isScoring)
                const Column(
                  children: [
                    SizedBox(height: 12),
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(
                        color: AppTheme.levelEasy,
                        strokeWidth: 3,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      '採点中...',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.levelEasy,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  '$_currentScore',
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.levelEasy,
                    letterSpacing: -1,
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isScoring
                      ? null
                      : () {
                          if (widget.attempt == 1) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ResultScreen(
                                  level: widget.level,
                                  prompt: _promptController.text,
                                  attempt: widget.attempt,
                                  score: _currentScore,
                                  feedback: _scoringResult?.feedback ?? '',
                                  goodPoints: _scoringResult?.goodPoints ?? [],
                                  improvementPoints: _scoringResult?.improvementPoints ?? [],
                                  hintsUsed: _hintsUsed,
                                ),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FinalResultScreen(
                                  level: widget.level,
                                  firstPrompt: widget.firstPrompt ?? '',
                                  secondPrompt: _promptController.text,
                                  firstScore: widget.firstScore ?? 0,
                                  secondScore: _currentScore,
                                  finalFeedback: _scoringResult?.feedback ?? '2回目の挑戦が完了しました。',
                                  firstFeedback: widget.firstFeedback ?? '',
                                  firstGoodPoints: widget.firstGoodPoints ?? [],
                                  firstImprovementPoints: widget.firstImprovementPoints ?? [],
                                  secondGoodPoints: _scoringResult?.goodPoints ?? [],
                                  secondImprovementPoints: _scoringResult?.improvementPoints ?? [],
                                  hintsUsed: (widget.firstHintsUsed ?? 0) + _hintsUsed,
                                  promptDiff: _scoringResult?.promptDiff ?? '',
                                ),
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.feedback_outlined),
                  label: const Text('フィードバックを見る'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.levelEasy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── ヒント表示エリア ──
  Widget _buildHintDisplay() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb, size: 20, color: Colors.amber.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ヒント $_hintsUsed',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _hintTexts[_hintsUsed - 1],
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.amber.shade900,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _showHint = false),
            child: Icon(Icons.close, size: 18, color: Colors.amber.shade400),
          ),
        ],
      ),
    );
  }

  // ── 下部入力バー ──
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // ヒントボタン
            _buildHintButton(),
            const SizedBox(width: 12),
            // プロンプト入力欄
            Expanded(
              child: TextField(
                controller: _promptController,
                enabled: !_hasSubmitted,
                maxLines: 2, // 2行分表示
                minLines: 1, // 最低1行
                decoration: InputDecoration(
                  hintText: 'プロンプトを入力...',
                  hintStyle: const TextStyle(color: AppTheme.textLight),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryPurple,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // 送信ボタン
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _hasSubmitted
                      ? [Colors.grey, Colors.grey.shade400]
                      : [AppTheme.primaryPurple, AppTheme.primaryPurpleLight],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color:
                        (_hasSubmitted ? Colors.grey : AppTheme.primaryPurple)
                            .withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: _isLoading || _hasSubmitted
                    ? null
                    : () async {
                        final promptText = _promptController.text;
                        if (promptText.isEmpty) return;

                        setState(() {
                          _isLoading = true;
                          _errorMessage = null;
                        });
                        _countdownTimer?.cancel();
                        _startProgressTimer();

                        try {
                          final generatedHtml = await _geminiService
                              .generateHtml(promptText);

                          _stopProgressTimer();
                          setState(() {
                            _hasSubmitted = true;
                            _isLoading = false;
                            _isScoring = true;
                            _activePreviewIndex = 1; // 生成されたプロダクトに自動切り替え
                            _generatedHtml = generatedHtml;
                          });

                          // スコア計算（HTML表示後にバックグラウンドで実行）
                          final scoringResult = await _scoringService.scoreHtml(
                            targetHtml: _targetHtml,
                            generatedHtml: generatedHtml,
                            userPrompt: promptText,
                          );
                          if (mounted) {
                            final hintPenalty = _hintsUsed * 5;
                            final adjustedScore =
                                (scoringResult.score - hintPenalty).clamp(0, 100);
                            setState(() {
                              _scoringResult = scoringResult;
                              _currentScore = adjustedScore;
                              _isScoring = false;
                            });
                          }
                        } catch (e) {
                          _stopProgressTimer();
                          setState(() {
                            _isLoading = false;
                            _progressPercent = 0.0;
                            _errorMessage = e.toString().replaceFirst(
                              'Exception: ',
                              '',
                            );
                          });
                        }
                      },
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── タイマーバッジ ──
  Widget _buildTimerBadge() {
    if (_hasSubmitted || widget.attempt == 2) return const SizedBox.shrink();

    final Color timerColor;
    if (_remainingSeconds <= 10) {
      timerColor = Colors.red;
    } else if (_remainingSeconds <= 30) {
      timerColor = Colors.orange;
    } else {
      timerColor = AppTheme.textMedium;
    }

    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeText = '$minutes:${seconds.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: timerColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: timerColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 14, color: timerColor),
          const SizedBox(width: 4),
          Text(
            timeText,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: timerColor,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  // ── ヒントボタン ──
  Widget _buildHintButton() {
    final canUseHint = _hintsUsed < _maxHints;
    return GestureDetector(
      onTap: canUseHint
          ? () {
              setState(() {
                _hintsUsed++;
                _showHint = true;
              });
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: canUseHint ? Colors.amber.shade50 : Colors.grey.shade100,
          shape: BoxShape.circle,
          border: Border.all(
            color: canUseHint ? Colors.amber.shade300 : Colors.grey.shade300,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 22,
              color: canUseHint ? Colors.amber.shade700 : Colors.grey.shade400,
            ),
            // 残りヒント数バッジ
            if (canUseHint)
              Positioned(
                right: -6,
                top: -6,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.amber.shade600,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${_maxHints - _hintsUsed}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── 退出確認ダイアログ ──
  void _showExitDialog(BuildContext context) {
    setState(() => _isDialogOpen = true);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('ゲームを終了しますか？'),
        content: const Text('進行中のデータは保存されません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: Text('終了する', style: TextStyle(color: AppTheme.levelHard)),
          ),
        ],
      ),
    ).then((_) {
      if (mounted) setState(() => _isDialogOpen = false);
    });
  }
}
