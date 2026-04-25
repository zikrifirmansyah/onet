import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../utils/onet_logic.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  static const List<String> emoticons = [
    '😀', '😂', '😍', '😎', '🥳', '😡', '😱', '🥶', '🤢', '🤠',
    '👻', '👽', '🤖', '💩', '🐵', '🐶', '🐱', '🐭', '🐹', '🐰',
    '🦊', '🐻', '🐼', '🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🐒'
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GameProvider>(context);
    final board = provider.board;
    
    // Board columns & rows include padding (+2). 
    int cols = board.isNotEmpty ? board[0].length : 0;
    int rows = board.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Level ${provider.currentLevel.levelNumber}'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                'Waktu: ${provider.timeLeft}s',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          if (provider.isGameOver)
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    provider.timeLeft == 0 ? 'Waktu Habis! Game Over!' : 'Tidak ada kecocokan lagi! Game Over!', 
                    style: const TextStyle(fontSize: 24, color: Colors.red, fontWeight: FontWeight.bold)
                  ),
                ),
                ElevatedButton(
                  onPressed: () => provider.retryLevel(),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          if (provider.isVictory)
            Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Level Selesai!', style: TextStyle(fontSize: 24, color: Colors.green)),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () => provider.retryLevel(),
                      child: const Text('Ulangi Level'),
                    ),
                    const SizedBox(width: 16),
                    if (provider.levels.indexOf(provider.currentLevel) < provider.levels.length - 1)
                      ElevatedButton(
                        onPressed: () => provider.nextLevel(),
                        child: const Text('Lanjut Level Berikutnya'),
                      ),
                  ],
                ),
              ],
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (cols == 0) return const SizedBox();
                double cellSize = constraints.maxWidth / cols;
                return Stack(
                  children: [
                    GridView.builder(
                      physics: const NeverScrollableScrollPhysics(), // Non-scrollable untuk papan game
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                      ),
                      itemCount: cols * rows,
                      itemBuilder: (context, index) {
                        int y = index ~/ cols;
                        int x = index % cols;
                        int tileValue = board[y][x];
                        
                        bool isSelected = provider.firstSelected == Point(x, y);
                        // Saat menyambung, beri animasi membesar juga pada kotak ke-2
                        if (provider.isConnecting && provider.connectionPath != null) {
                          if (provider.connectionPath!.last == Point(x, y)) {
                            isSelected = true;
                          }
                        }

                        if (tileValue == 0) {
                          return const SizedBox(); // Ruang kosong (padding & yang sudah dihilangkan)
                        }

                        return GestureDetector(
                          onTap: () => provider.selectTile(x, y),
                          child: AnimatedScale(
                            scale: isSelected ? 1.15 : 1.0,
                            duration: const Duration(milliseconds: 150),
                            child: Container(
                              margin: const EdgeInsets.all(2.0),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.orange : Colors.blueAccent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? Colors.red : Colors.transparent,
                                  width: 2,
                                )
                              ),
                              child: Center(
                                child: Text(
                                  emoticons[(tileValue - 1) % emoticons.length],
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (provider.connectionPath != null)
                      IgnorePointer(
                        child: CustomPaint(
                          size: Size(constraints.maxWidth, constraints.maxHeight),
                          painter: PathPainter(
                            pathPoints: provider.connectionPath!,
                            cellSize: cellSize,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PathPainter extends CustomPainter {
  final List<Point> pathPoints;
  final double cellSize;

  PathPainter({required this.pathPoints, required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    if (pathPoints.isEmpty) return;

    final paint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 6.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (int i = 0; i < pathPoints.length; i++) {
      final point = pathPoints[i];
      final centerX = (point.x + 0.5) * cellSize;
      final centerY = (point.y + 0.5) * cellSize;
      
      if (i == 0) {
        path.moveTo(centerX, centerY);
      } else {
        path.lineTo(centerX, centerY);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant PathPainter oldDelegate) => true;
}