class Tile {
  final int id;
  final String content;
  int row;
  int col;
  bool isMatched;
  bool isSelected;
  bool isHint;

  Tile({
    required this.id,
    required this.content,
    required this.row,
    required this.col,
    this.isMatched = false,
    this.isSelected = false,
    this.isHint = false,
  });

  Tile copyWith({
    int? id,
    String? content,
    int? row,
    int? col,
    bool? isMatched,
    bool? isSelected,
    bool? isHint,
  }) {
    return Tile(
      id: id ?? this.id,
      content: content ?? this.content,
      row: row ?? this.row,
      col: col ?? this.col,
      isMatched: isMatched ?? this.isMatched,
      isSelected: isSelected ?? this.isSelected,
      isHint: isHint ?? this.isHint,
    );
  }

  @override
  String toString() {
    return 'Tile(id: $id, content: $content, row: $row, col: $col, matched: $isMatched)';
  }
}

