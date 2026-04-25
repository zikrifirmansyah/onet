import 'dart:collection';

class Point {
  final int x;
  final int y;
  Point(this.x, this.y);

  @override
  bool operator ==(Object other) => other is Point && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);
}

class _Node {
  final int x, y, dir, turns;
  final _Node? parent;
  _Node(this.x, this.y, this.dir, this.turns, [this.parent]);
}

class OnetLogic {
  // Mendapatkan path (jalur) jika Point p1 dan p2 bisa dihubungkan
  static List<Point>? getPath(List<List<int>> board, Point p1, Point p2) {
    if (p1 == p2) return null;
    if (board[p1.y][p1.x] == 0 || board[p2.y][p2.x] == 0) return null;
    if (board[p1.y][p1.x] != board[p2.y][p2.x]) return null;

    int rows = board.length;
    int cols = board[0].length;
    
    // Menyimpan jumlah belokan minimum ke suatu titik
    List<List<int>> minTurns = List.generate(rows, (_) => List.filled(cols, 999));
    
    // Arah: 0=Atas, 1=Bawah, 2=Kiri, 3=Kanan
    List<int> dx = [0, 0, -1, 1];
    List<int> dy = [-1, 1, 0, 0];

    Queue<_Node> queue = Queue();
    queue.add(_Node(p1.x, p1.y, -1, 0));
    minTurns[p1.y][p1.x] = 0;

    while (queue.isNotEmpty) {
      var curr = queue.removeFirst();
      if (curr.x == p2.x && curr.y == p2.y && curr.turns <= 2) {
        List<Point> path = [];
        _Node? node = curr;
        while (node != null) {
          path.add(Point(node.x, node.y));
          node = node.parent;
        }
        return path.reversed.toList();
      }

      for (int i = 0; i < 4; i++) {
        int nx = curr.x + dx[i];
        int ny = curr.y + dy[i];

        if (nx >= 0 && nx < cols && ny >= 0 && ny < rows) {
          int newTurns = curr.turns + ((curr.dir != -1 && curr.dir != i) ? 1 : 0);
          if (newTurns <= 2 && (board[ny][nx] == 0 || (nx == p2.x && ny == p2.y))) {
            if (newTurns <= minTurns[ny][nx]) {
              minTurns[ny][nx] = newTurns;
              queue.add(_Node(nx, ny, i, newTurns, curr));
            }
          }
        }
      }
    }
    return null;
  }

  // Mengecek apakah masih ada minimal satu pasangan yang bisa dicocokkan
  static bool hasAvailableMatch(List<List<int>> board) {
    Map<int, List<Point>> tilesMap = {};
    
    // Kumpulkan semua posisi ikon berdasarkan jenis/angkanya
    for (int y = 0; y < board.length; y++) {
      for (int x = 0; x < board[y].length; x++) {
        int val = board[y][x];
        if (val != 0) {
          tilesMap.putIfAbsent(val, () => []).add(Point(x, y));
        }
      }
    }

    // Cek semua kombinasi pasangan untuk setiap jenis ikon
    for (var points in tilesMap.values) {
      for (int i = 0; i < points.length; i++) {
        for (int j = i + 1; j < points.length; j++) {
          if (getPath(board, points[i], points[j]) != null) {
            return true; // Ditemukan setidaknya 1 kecocokan
          }
        }
      }
    }
    
    return false; // Tidak ada kecocokan yang tersedia
  }
}