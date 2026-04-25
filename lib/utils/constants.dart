import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFF00BFA6);
  static const Color accent = Color(0xFFFF6584);
  static const Color background = Color(0xFFF8F9FA);
  static const Color darkBackground = Color(0xFF2D3142);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color selected = Color(0xFFFFD93D);
  static const Color matched = Color(0xFF6BCB77);
  static const Color textPrimary = Color(0xFF2D3142);
  static const Color textSecondary = Color(0xFF9BA4B5);
  static const Color border = Color(0xFFE8E8E8);
  static const Color path = Color(0xFFFF6584);
}

class GameConstants {
  static const List<String> animalEmojis = [
    '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼',
    '🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🐵', '🐔',
    '🐧', '🐦', '🐤', '🦆', '🦅', '🦉', '🦇', '🐺',
    '🐗', '🐴', '🦄', '🐝', '🐛', '🦋', '🐌', '🐞',
  ];

  static const List<String> foodEmojis = [
    '🍎', '🍐', '🍊', '🍋', '🍌', '🍉', '🍇', '🍓',
    '🍈', '🍒', '🍑', '🍍', '🥝', '🍅', '🥑', '🍆',
    '🥔', '🥕', '🌽', '🌶️', '🥒', '🥦', '🍄', '🥜',
    '🌰', '🍞', '🥐', '🥖', '🥨', '🥞', '🧀', '🍖',
  ];

  static const List<String> sportEmojis = [
    '⚽', '🏀', '🏈', '⚾', '🎾', '🏐', '🏉', '🎱',
    '🏓', '🏸', '🥅', '🏒', '🏑', '🏏', '⛳', '🏹',
    '🥊', '🥋', '⛸️', '🎣', '🚣', '🏊', '🏄', '🛀',
    '⛹️', '🏋️', '🚴', '🚵', '🏇', '🥇', '🥈', '🥉',
  ];

  static const double defaultTileSize = 50.0;
  static const double defaultSpacing = 4.0;
  static const int defaultTimeLimit = 180;
}

enum GameTheme { animals, food, sports }

enum GameStatus { idle, playing, paused, won, lost }

enum TileState { normal, selected, matched, hint }

