class Level {
  final int levelNumber;
  final int rows;
  final int columns;
  final int timeLimit; // dalam detik
  final int iconTypes; // variasi ikon/gambar

  const Level({
    required this.levelNumber,
    required this.rows,
    required this.columns,
    required this.timeLimit,
    required this.iconTypes,
  });
}