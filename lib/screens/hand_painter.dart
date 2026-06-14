import 'package:flutter/material.dart';

class HandLandmarkPainter extends CustomPainter {
  // Array berisi 126 angka koordinat (x,y,z) dari frame saat ini
  final List<double> landmarks126;

  HandLandmarkPainter({required this.landmarks126});

  // Daftar pasangan titik untuk menggambar garis (tulang jari) sesuai standar MediaPipe
  static const List<List<int>> connections = [
    [0, 1], [1, 2], [2, 3], [3, 4], // Jempol
    [0, 5], [5, 6], [6, 7], [7, 8], // Telunjuk
    [5, 9], [9, 10], [10, 11], [11, 12], // Tengah
    [9, 13], [13, 14], [14, 15], [15, 16], // Manis
    [13, 17], [0, 17], [17, 18], [18, 19], [19, 20] // Kelingking & Telapak
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks126.isEmpty || landmarks126.length != 126) {
      print("⚠️ BATAL GAMBAR: Panjang array hanya ${landmarks126.length}");
      return;
    }

    final paintPoint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 5
      ..style = PaintingStyle.fill;

    final paintLine = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Fungsi internal untuk menggambar 1 tangan (63 data: 21 titik x 3 koordinat)
    void drawHand(int startIndex) {
      // 1. Gambar Garis (Tulang)
      for (var connection in connections) {
        int point1 = connection[0];
        int point2 = connection[1];

        // x, y biasanya ada di indeks 0 dan 1. z (kedalaman) diabaikan untuk visualisasi 2D
        // Kita balik sumbu X-nya dengan (1.0 - nilai_asli)
        double x1 =
            (1.0 - landmarks126[startIndex + (point1 * 3)]) * size.width;
        double y1 = landmarks126[startIndex + (point1 * 3) + 1] *
            size.height; // Y TETAP

        double x2 =
            (1.0 - landmarks126[startIndex + (point2 * 3)]) * size.width;
        double y2 = landmarks126[startIndex + (point2 * 3) + 1] *
            size.height; // Y TETAP

        // Hanya gambar jika koordinatnya valid (tidak 0.0 jika tidak terdeteksi)
        if (x1 > 0 && y1 > 0 && x2 > 0 && y2 > 0) {
          canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paintLine);
        }
      }

      // 2. Gambar Titik (Sendi)
      for (int i = 0; i < 21; i++) {
        double x = (1.0 - landmarks126[startIndex + (i * 3)]) * size.width;
        double y =
            landmarks126[startIndex + (i * 3) + 1] * size.height; // Y TETAP

        if (x > 0 && y > 0) {
          canvas.drawCircle(Offset(x, y), 4, paintPoint);
        }
      }
    }

    // Eksekusi gambar untuk Tangan 1 (Indeks 0 - 62)
    drawHand(0);
    // Eksekusi gambar untuk Tangan 2 (Indeks 63 - 125)
    drawHand(63);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
