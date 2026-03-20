import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import 'result_screen.dart';
import 'final_result_screen.dart';
import '../widgets/html_preview.dart';
import '../services/gemini_service.dart';
import '../services/scoring_service.dart';

const _playBgColor = Color(0xFF0A0A1A);
const _playPanelBg = Color(0xFF080818);
const _playCyan = Color(0xFF00BFFF);
const _playPurple = Color(0xFFAA44FF);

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
  bool _hasSubmitted = false;
  bool _isLoading = false;
  bool _isScoring = false;
  int _currentScore = 0;
  final GeminiService _geminiService = GeminiService();
  final ScoringService _scoringService = ScoringService();
  ScoringResult? _scoringResult;
  double _progressPercent = 0.0;
  Timer? _progressTimer;

  bool _isDialogOpen = false;
  bool _hintButtonHovered = false;
  bool _feedbackButtonHovered = false;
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
    if (_promptController.text.isEmpty) {
      Navigator.popUntil(context, (route) => route.isFirst);
      return;
    }
    _submitPrompt();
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

        .overlay.clear { border: 3px solid var(--primary-color); }
        .overlay.time-up { border: 3px solid #f44336; }

        .overlay h2 { margin-top: 0; }
        .overlay.clear h2 { color: var(--primary-color); }
        .overlay.time-up h2 { color: #f44336; }

        .score-display { font-size: 3rem; font-weight: bold; color: #333; margin: 10px 0; }
        .clear-details { margin: 10px 0; text-align: left; display: inline-block; }
        .clear-details p { margin: 4px 0; font-size: 0.95rem; color: #555; }
    </style>
</head>
<body>
    <h1>神経衰弱</h1>
    <div class="dashboard">
        <span>スコア: <span id="score">0</span></span>
        <span>時間: <span id="time">60</span>秒</span>
        <span>ミス: <span id="miss">0</span></span>
    </div>
    <button id="start-btn">ゲームスタート</button>
    <div class="board-container">
        <div id="board" class="board"></div>
        <div id="overlay" class="overlay">
            <h2 id="message-title"></h2>
            <div id="clear-details" class="clear-details">
                <p>基本スコア: <span id="base-score"></span>点</p>
                <p>残り時間: <span id="time-left-bonus"></span>秒</p>
                <p>ボーナス: +<span id="bonus-points"></span>点</p>
            </div>
            <div class="score-display"><span id="final-score"></span>点</div>
            <p id="message-text"></p>
        </div>
    </div>

    <script>
        const EMOJIS = ['🐶','🐱','🐭','🐹','🐰','🦊','🐻','🐼'];
        const SCORE_PER_MATCH = 100;
        const MISS_PENALTY = 10;
        const TIME_BONUS_FACTOR = 5;

        let flippedCards = [];
        let matchedPairs = 0;
        let score = 0;
        let missCount = 0;
        let timeLeft = 60;
        let timerId = null;
        let isPlaying = false;

        const boardEl = document.getElementById('board');
        const scoreEl = document.getElementById('score');
        const timeEl = document.getElementById('time');
        const missEl = document.getElementById('miss');
        const startBtn = document.getElementById('start-btn');
        const overlayEl = document.getElementById('overlay');
        const messageTitleEl = document.getElementById('message-title');
        const messageTextEl = document.getElementById('message-text');
        const clearDetailsEl = document.getElementById('clear-details');
        const baseScoreEl = document.getElementById('base-score');
        const timeLeftBonusEl = document.getElementById('time-left-bonus');
        const bonusPointsEl = document.getElementById('bonus-points');
        const finalScoreEl = document.getElementById('final-score');

        function initGame() {
            score = 0; missCount = 0; timeLeft = 60; matchedPairs = 0; flippedCards = [];
            scoreEl.textContent = 0; timeEl.textContent = 60; missEl.textContent = 0;
            overlayEl.style.display = 'none';
            overlayEl.className = 'overlay';
            boardEl.innerHTML = '';
            boardEl.style.pointerEvents = 'none';

            const cards = [...EMOJIS, ...EMOJIS].sort(() => Math.random() - 0.5);
            cards.forEach(emoji => {
                const card = document.createElement('div');
                card.className = 'card';
                card.innerHTML = \`<div class="card-face card-back"></div><div class="card-face card-front">\${emoji}</div>\`;
                card.addEventListener('click', () => onCardClick(card));
                boardEl.appendChild(card);
            });
        }

        function onCardClick(card) {
            if (!isPlaying || flippedCards.length >= 2 || card.classList.contains('flipped') || card.classList.contains('matched')) return;
            card.classList.add('flipped');
            flippedCards.push(card);
            if (flippedCards.length === 2) {
                const [card1, card2] = flippedCards;
                const emoji1 = card1.querySelector('.card-front').textContent;
                const emoji2 = card2.querySelector('.card-front').textContent;
                if (emoji1 === emoji2) {
                    score += SCORE_PER_MATCH;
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

      /* === ベース === */
      *, *::before, *::after { box-sizing: border-box; }

      body {
        margin: 0;
        padding: 0;
        min-height: 100vh;
        background: linear-gradient(160deg, #fdf6e3 0%, #fbeac8 50%, #f5d9a8 100%);
        font-family: "Noto Serif JP", "Hiragino Mincho ProN", "Yu Mincho", serif;
        display: flex;
        flex-direction: column;
        align-items: center;
        padding: 30px 16px 40px;
        position: relative;
        overflow-x: hidden;
      }

      /* === コンテナ === */
      .container {
        width: 100%;
        max-width: 420px;
        display: flex;
        flex-direction: column;
        align-items: center;
        position: relative;
        z-index: 1;
      }

      /* === 鳥居 === */
      .torii {
        width: 260px;
        height: 100px;
        position: relative;
        margin-bottom: 12px;
        flex-shrink: 0;
      }
      .torii svg { width: 100%; height: 100%; }

      /* === タイトル === */
      h1 {
        font-size: 2.2rem;
        font-weight: 900;
        color: #7a2e0e;
        letter-spacing: 0.3em;
        margin: 0 0 20px;
        text-shadow: 1px 1px 0 rgba(255,200,100,0.5);
      }

      /* === おみくじ筒 === */
      .omikuji-box {
        width: 120px;
        height: 170px;
        position: relative;
        margin-bottom: 24px;
        cursor: pointer;
      }

      .cylinder-body {
        width: 100%;
        height: 100%;
        border-radius: 50% / 15%;
        background: linear-gradient(135deg, #c8360a 0%, #9b1c00 40%, #7a1500 100%);
        box-shadow:
          inset 4px 0 12px rgba(255,255,255,0.15),
          inset -4px 0 12px rgba(0,0,0,0.3),
          0 8px 24px rgba(155,28,0,0.4);
        display: flex;
        align-items: center;
        justify-content: center;
        position: relative;
        overflow: hidden;
      }

      .cylinder-body::before {
        content: "";
        position: absolute;
        top: 0; left: 10%; right: 10%;
        height: 30%;
        background: linear-gradient(to bottom, rgba(255,255,255,0.2), transparent);
        border-radius: 50%;
      }

      .cylinder-label {
        writing-mode: vertical-rl;
        font-size: 1.4rem;
        font-weight: 700;
        color: #fde68a;
        letter-spacing: 0.2em;
        text-shadow: 0 1px 4px rgba(0,0,0,0.5);
        position: relative;
        z-index: 1;
      }

      @keyframes shake {
        0%,100% { transform: rotate(0deg); }
        15% { transform: rotate(-8deg); }
        30% { transform: rotate(8deg); }
        45% { transform: rotate(-6deg); }
        60% { transform: rotate(6deg); }
        75% { transform: rotate(-3deg); }
        90% { transform: rotate(3deg); }
      }
      .omikuji-box.shake { animation: shake 0.6s ease; }

      /* === 短冊ラッパー === */
      .tanzaku-wrapper {
        perspective: 600px;
        margin-bottom: 20px;
        min-height: 100px;
      }

      /* === 短冊 === */
      .tanzaku {
        width: 80px;
        min-height: 100px;
        background: linear-gradient(to bottom, #fffde7, #fff8e1);
        border: 1px solid #d4b483;
        border-radius: 4px 4px 8px 8px;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 12px 0;
        box-shadow:
          2px 2px 8px rgba(0,0,0,0.15),
          inset 0 0 12px rgba(255,240,180,0.6);
        position: relative;
      }

      .tanzaku::before {
        content: "";
        position: absolute;
        top: 0; left: 50%;
        transform: translateX(-50%);
        width: 12px; height: 8px;
        background: #c8a040;
        border-radius: 0 0 4px 4px;
      }

      /* === 結果テキスト === */
      .result {
        writing-mode: vertical-rl;
        font-size: 2.8rem;
        font-weight: 900;
        letter-spacing: 0.1em;
        color: #374151;
        line-height: 1;
        transition: color 0.4s;
      }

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
        'ヒント2: おみくじの見た目に触れてみよう。',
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
        return 'カンタン';
      case 2:
        return 'フツウ';
      case 3:
        return 'ムズカシイ';
      default:
        return '';
    }
  }

  // ignore: unused_element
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

  Future<void> _submitPrompt() async {
    final promptText = _promptController.text;
    if (promptText.isEmpty) return;
    setState(() { _isLoading = true; _errorMessage = null; });
    _countdownTimer?.cancel();
    _startProgressTimer();
    try {
      final generatedHtml = await _geminiService.generateHtml(promptText);
      _stopProgressTimer();
      setState(() { _hasSubmitted = true; _isLoading = false; _isScoring = true; _generatedHtml = generatedHtml; });
      final scoringResult = await _scoringService.scoreHtml(targetHtml: _targetHtml, generatedHtml: generatedHtml, userPrompt: promptText);
      if (mounted) {
        final hintPenalty = _hintsUsed * 5;
        final adjustedScore = (scoringResult.score - hintPenalty).clamp(0, 100);
        setState(() { _scoringResult = scoringResult; _currentScore = adjustedScore; _isScoring = false; });
      }
    } catch (e) {
      _stopProgressTimer();
      setState(() { _isLoading = false; _progressPercent = 0.0; _errorMessage = e.toString().replaceFirst('Exception: ', ''); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _playBgColor,
      body: Column(
        children: [
          _buildHeader(),
          const Divider(color: Color(0xFF2A2A4A), height: 1, thickness: 1),
          Expanded(child: _buildMainContent()),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => _showExitDialog(context),
                  child: const Icon(Icons.close, size: 20, color: Colors.white54),
                ),
                const SizedBox(width: 12),
                Text(
                  '目標プロダクトを再現セヨ',
                  style: GoogleFonts.dotGothic16(fontSize: 18, color: _playCyan),
                ),
                const Spacer(),
                Text(
                  'レベル：$_levelLabel',
                  style: GoogleFonts.dotGothic16(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
            _buildTimerBadge(),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildPreviewPanel(
                  title: '目標プロダクト',
                  color: _playCyan,
                  child: _buildTargetPreview(),
                ),
              ),
              const SizedBox(width: 1),
              Expanded(
                child: _buildPreviewPanel(
                  title: 'あなたのプロダクト',
                  color: _playPurple,
                  child: _buildGeneratedPreview(),
                ),
              ),
            ],
          );
        } else {
          // モバイル表示: 切り替えスイッチを導入
          return Column(
            children: [
              Expanded(
                child: _buildPreviewPanel(
                  title: '目標プロダクト',
                  color: _playCyan,
                  child: _buildTargetPreview(),
                ),
              ),
              const SizedBox(height: 1),
              Expanded(
                child: _buildPreviewPanel(
                  title: 'あなたのプロダクト',
                  color: _playPurple,
                  child: _buildGeneratedPreview(),
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildPreviewPanel({
    required String title,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _playPanelBg,
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              title,
              style: GoogleFonts.dotGothic16(fontSize: 11, color: color),
            ),
          ),
          Expanded(
            child: ClipRect(child: child),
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
      return Container(
        color: _playPanelBg,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: _playPurple),
              const SizedBox(height: 16),
              Text(
                'Geminiが生成中... ${_progressPercent.toInt()}%',
                style: GoogleFonts.dotGothic16(fontSize: 13, color: Colors.white54),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        color: const Color(0xFF1A0808),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 40, color: Colors.red.shade400),
            const SizedBox(height: 12),
            Text(
              '生成に失敗しました',
              style: GoogleFonts.dotGothic16(
                fontSize: 15,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade900.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.red.shade700),
              ),
              child: Text(
                _errorMessage!,
                style: GoogleFonts.dotGothic16(fontSize: 12, color: Colors.red.shade300, height: 1.5),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'プロンプトを修正して再送信してください',
              style: GoogleFonts.dotGothic16(fontSize: 12, color: Colors.white30),
            ),
          ],
        ),
      );
    }

    if (_hasSubmitted && _generatedHtml.isNotEmpty) {
      return Column(
        children: [
          Expanded(
            child: HtmlPreview(
              htmlContent: _generatedHtml,
              viewId: 'generated_preview_${widget.level}',
              interactive: !_isDialogOpen,
            ),
          ),
        ],
      );
    }

    return Container(
      color: _playPanelBg,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: _playPurple.withValues(alpha: 0.3), width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.upload_file_outlined, size: 36, color: _playPurple.withValues(alpha: 0.4)),
            ),
            const SizedBox(height: 16),
            Text(
              '入力を待っています・・・',
              style: GoogleFonts.dotGothic16(fontSize: 13, color: Colors.white54),
            ),
            const SizedBox(height: 6),
            Text(
              'プロンプトを入力して生成しよう！',
              style: GoogleFonts.dotGothic16(fontSize: 10, color: Colors.white30),
            ),
          ],
        ),
      ),
    );
  }

  // ── 下部入力バー ──
  Widget _buildBottomBar() {
    final canUseHint = _hintsUsed < _maxHints;
    return Container(
      color: const Color(0xFF050510),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(color: Color(0xFF1A1A3A), height: 1, thickness: 1),
            // 送信済み：スコア＋フィードバックボタン
            if (_hasSubmitted)
              SizedBox(
                height: 88,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: _isScoring
                      ? Row(children: [
                          const SizedBox(width: 24, height: 24,
                              child: CircularProgressIndicator(color: _playCyan, strokeWidth: 2)),
                          const SizedBox(width: 14),
                          Text('採点中...', style: GoogleFonts.dotGothic16(fontSize: 18, color: Colors.white38)),
                        ])
                      : Row(
                          children: [
                            // スコア：FittedBox で高さいっぱいに自動拡大
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.fitHeight,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'スコア：$_currentScore点',
                                  style: GoogleFonts.dotGothic16(fontSize: 200, color: _playCyan),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // フィードバックボタン：ホバーでスケール＋ボーダー
                            MouseRegion(
                              onEnter: (_) => setState(() => _feedbackButtonHovered = true),
                              onExit: (_) => setState(() => _feedbackButtonHovered = false),
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: _navigateToFeedback,
                                child: AnimatedScale(
                                  scale: _feedbackButtonHovered ? 1.06 : 1.0,
                                  duration: const Duration(milliseconds: 150),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: _playPurple,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _feedbackButtonHovered
                                            ? Colors.white.withValues(alpha: 0.6)
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.arrow_forward_rounded, size: 22, color: Colors.white),
                                        const SizedBox(width: 10),
                                        Text('フィードバックを見る',
                                            style: GoogleFonts.dotGothic16(fontSize: 18, color: Colors.white)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              )
            // 未送信：ヒント＋入力＋送信 の一列
            else
              Row(
                children: [
                  // ヒントボタン（アイコンのみ・ホバー付き）
                  MouseRegion(
                    onEnter: (_) => setState(() => _hintButtonHovered = true),
                    onExit: (_) => setState(() => _hintButtonHovered = false),
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _showHintModal,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                        color: _hintButtonHovered
                            ? _playCyan.withValues(alpha: 0.08)
                            : Colors.transparent,
                        child: Icon(
                          Icons.lightbulb_outline,
                          size: 26,
                          color: canUseHint
                              ? (_hintButtonHovered ? _playCyan : _playCyan.withValues(alpha: 0.7))
                              : Colors.white24,
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 28, color: const Color(0xFF2A2A4A)),
                  // テキストフィールド
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        controller: _promptController,
                        style: GoogleFonts.dotGothic16(fontSize: 13, color: Colors.white),
                        cursorColor: _playCyan,
                        decoration: InputDecoration(
                          hintText: 'プロンプトを入力...',
                          hintStyle: GoogleFonts.dotGothic16(fontSize: 13, color: Colors.white30),
                          border: InputBorder.none,
                          filled: true,
                          fillColor: Colors.transparent,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        onSubmitted: !_isLoading ? (_) => _submitPrompt() : null,
                      ),
                    ),
                  ),
                  Container(width: 1, height: 28, color: const Color(0xFF2A2A4A)),
                  // 送信ボタン
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _isLoading ? null : _submitPrompt,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 16),
                      color: _playPurple.withValues(alpha: 0.15),
                      child: _isLoading
                          ? const SizedBox(width: 18, height: 18,
                              child: CircularProgressIndicator(color: _playPurple, strokeWidth: 2))
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.send, size: 16, color: _playPurple),
                                const SizedBox(width: 6),
                                Text('送信',
                                    style: GoogleFonts.dotGothic16(fontSize: 12, color: _playPurple)),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // ── ヒントモーダル ──
  Future<void> _showHintModal() async {
    int currentHints = _hintsUsed;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final canAdd = currentHints < _maxHints;
          return Dialog(
            backgroundColor: const Color(0xFF0A0A1A),
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Color(0xFF2A2A4A), width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480, maxHeight: 520),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ヘッダー
                    Row(
                      children: [
                        Text('ヒント',
                            style: GoogleFonts.dotGothic16(fontSize: 16, color: _playCyan)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F0F2A),
                            border: Border.all(
                              color: canAdd
                                  ? _playCyan.withValues(alpha: 0.4)
                                  : Colors.white12,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '残り ${_maxHints - currentHints} 回',
                            style: GoogleFonts.dotGothic16(
                              fontSize: 11,
                              color: canAdd ? _playCyan : Colors.white24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white24, width: 1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.close, size: 16, color: Colors.white54),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Color(0xFF2A2A4A), height: 1),
                    const SizedBox(height: 12),
                    // 注意書き
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD43B).withValues(alpha: 0.06),
                        border: Border.all(
                          color: const Color(0xFFFFD43B).withValues(alpha: 0.4),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: Color(0xFFFFD43B), size: 14),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'ヒントを使うと減点になるゾ！',
                              style: GoogleFonts.dotGothic16(
                                fontSize: 11,
                                color: const Color(0xFFFFD43B).withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // ヒント一覧
                    if (currentHints == 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            'まだヒントがありません',
                            style: GoogleFonts.dotGothic16(
                                fontSize: 13, color: Colors.white24),
                          ),
                        ),
                      )
                    else
                      ...List.generate(currentHints, (i) => Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F0F2A),
                          border: Border.all(
                              color: _playCyan.withValues(alpha: 0.25), width: 1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${i + 1}.',
                                style: GoogleFonts.dotGothic16(
                                    fontSize: 12, color: _playCyan)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _hintTexts[i],
                                style: GoogleFonts.dotGothic16(
                                    fontSize: 12,
                                    color: Colors.white70,
                                    height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      )),
                    const SizedBox(height: 16),
                    // ヒント追加ボタン
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: canAdd
                            ? () => setDialogState(() => currentHints++)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _playPurple,
                          disabledBackgroundColor: const Color(0xFF2A2A4A),
                          disabledForegroundColor: Colors.white24,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          elevation: 0,
                        ),
                        child: Text(
                          canAdd ? '＋ ヒントを見ル' : 'すべて使用済み',
                          style: GoogleFonts.dotGothic16(
                              fontSize: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (mounted) setState(() => _hintsUsed = currentHints);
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
      timerColor = _playCyan;
    }

    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeText = '$minutes:${seconds.toString().padLeft(2, '0')}';

    return Container(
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

  // ── 退出確認ダイアログ ──
  void _navigateToFeedback() {
    if (widget.attempt == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => ResultScreen(
        level: widget.level,
        prompt: _promptController.text,
        attempt: widget.attempt,
        score: _currentScore,
        feedback: _scoringResult?.feedback ?? '',
        goodPoints: _scoringResult?.goodPoints ?? [],
        improvementPoints: _scoringResult?.improvementPoints ?? [],
        hintsUsed: _hintsUsed,
        targetHtml: _targetHtml,
        generatedHtml: _generatedHtml,
      )));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (context) => FinalResultScreen(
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
        targetHtml: _targetHtml,
        generatedHtml: _generatedHtml,
      )));
    }
  }

  void _showExitDialog(BuildContext context) {
    setState(() => _isDialogOpen = true);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F0F2A),
        titleTextStyle: GoogleFonts.dotGothic16(fontSize: 16, color: Colors.white),
        contentTextStyle: GoogleFonts.dotGothic16(fontSize: 13, color: Colors.white70),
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
