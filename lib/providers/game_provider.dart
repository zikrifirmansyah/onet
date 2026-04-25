import 'dart:async';
import 'package:flutter/material.dart';
import '../models/level.dart';
import '../utils/onet_logic.dart';

class GameProvider with ChangeNotifier {
  // Konfigurasi 10 Level
  final List<Level> levels = const [
    Level(levelNumber: 1, rows: 4, columns: 4, timeLimit: 60, iconTypes: 4),
    Level(levelNumber: 2, rows: 4, columns: 5, timeLimit: 75, iconTypes: 5),
    Level(levelNumber: 3, rows: 4, columns: 6, timeLimit: 90, iconTypes: 6),
    Level(levelNumber: 4, rows: 6, columns: 6, timeLimit: 120, iconTypes: 8),
    Level(levelNumber: 5, rows: 6, columns: 7, timeLimit: 150, iconTypes: 10),
    Level(levelNumber: 6, rows: 6, columns: 8, timeLimit: 180, iconTypes: 12),
    Level(levelNumber: 7, rows: 8, columns: 8, timeLimit: 240, iconTypes: 15),
    Level(levelNumber: 8, rows: 8, columns: 9, timeLimit: 270, iconTypes: 18),
    Level(levelNumber: 9, rows: 8, columns: 10, timeLimit: 300, iconTypes: 20),
    Level(levelNumber: 10, rows: 10, columns: 10, timeLimit: 360, iconTypes: 25),
  ];

  late Level currentLevel;
  List<List<int>> board = [];
  Point? firstSelected;
  List<Point>? connectionPath;
  bool isConnecting = false;
  
  int timeLeft = 0;
  Timer? _timer;
  bool isGameOver = false;
  bool isVictory = false;

  void startLevel(int levelIndex) {
    currentLevel = levels[levelIndex];
    timeLeft = currentLevel.timeLimit;
    isGameOver = false;
    isVictory = false;
    firstSelected = null;
    connectionPath = null;
    isConnecting = false;

    _generateBoard();

    // Pastikan papan awal bisa dimainkan (punya minimal 1 langkah)
    while (!OnetLogic.hasAvailableMatch(board) && board.expand((row) => row).any((cell) => cell != 0)) {
      _generateBoard();
    }

    _startTimer();
    notifyListeners();
  }

  void retryLevel() {
    int currentIndex = levels.indexOf(currentLevel);
    startLevel(currentIndex);
  }

  void nextLevel() {
    int currentIndex = levels.indexOf(currentLevel);
    if (currentIndex < levels.length - 1) {
      startLevel(currentIndex + 1);
    }
  }

  void _generateBoard() {
    // Papan aktual ditambah padding pinggiran (1 kotak kosong di setiap sisi)
    // agar pathfinder dapat melewati luar batas blok.
    int boardRows = currentLevel.rows + 2;
    int boardCols = currentLevel.columns + 2;
    
    board = List.generate(boardRows, (_) => List.filled(boardCols, 0));
    
    List<int> tiles = [];
    int totalPlayableTiles = currentLevel.rows * currentLevel.columns;
    
    // Pasangan icon (berjumlah kelipatan 2)
    for (int i = 0; i < totalPlayableTiles / 2; i++) {
      int iconType = (i % currentLevel.iconTypes) + 1;
      tiles.addAll([iconType, iconType]);
    }
    tiles.shuffle();

    int tileIndex = 0;
    for (int r = 1; r <= currentLevel.rows; r++) {
      for (int c = 1; c <= currentLevel.columns; c++) {
        board[r][c] = tiles[tileIndex++];
      }
    }
  }

  void selectTile(int x, int y) async {
    if (isConnecting || board[y][x] == 0 || isGameOver || isVictory) return;

    Point currentSelected = Point(x, y);
    
    if (firstSelected == null) {
      firstSelected = currentSelected;
    } else {
      if (firstSelected == currentSelected) {
        firstSelected = null; // Unselect
      } else {
        // Coba hubungkan
        List<Point>? path = OnetLogic.getPath(board, firstSelected!, currentSelected);
        if (path != null) {
          isConnecting = true;
          connectionPath = path;
          Point p1 = firstSelected!;
          Point p2 = currentSelected;
          notifyListeners();

          await Future.delayed(const Duration(milliseconds: 300));

          if (isConnecting) {
            board[p1.y][p1.x] = 0;
            board[p2.y][p2.x] = 0;
            _checkVictory();

            // Jika game belum menang dan tidak ada lagi yang bisa dicocokkan
            if (!isVictory && !OnetLogic.hasAvailableMatch(board)) {
              isGameOver = true;
              _timer?.cancel();
            }

            connectionPath = null;
            isConnecting = false;
            firstSelected = null;
            notifyListeners();
          }
          return;
        }
        
        // Jika kotak ke-2 tidak cocok/tidak bisa dihubungkan, kurangi waktu 5 detik
        timeLeft -= 5;
        if (timeLeft <= 0) {
          timeLeft = 0;
          isGameOver = true;
          _timer?.cancel();
        }
        firstSelected = null; // Batalkan pemilihan
      }
    }
    notifyListeners();
  }

  void _checkVictory() {
    bool allCleared = board.expand((row) => row).every((cell) => cell == 0);
    if (allCleared) {
      isVictory = true;
      _timer?.cancel();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft > 0 && !isVictory) {
        timeLeft--;
        notifyListeners();
      } else if (timeLeft == 0) {
        isGameOver = true;
        timer.cancel();
        notifyListeners();
      }
    });
  }
}