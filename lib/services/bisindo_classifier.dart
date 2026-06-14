import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class BisindoClassifier {
  // --- OTAK AI KITA (SOFT VOTING ENSEMBLE) ---
  Interpreter? _interpreterGRU;
  Interpreter? _interpreterCNN;
  Interpreter? _interpreterAbjad;

  final List<int> _inferenceTimes = [];
final List<int> _inferenceTimesAbjad = [];
int _kataCount = 0;
int _abjadCount = 0;
DateTime _kataStartTime = DateTime.now();
DateTime _abjadStartTime = DateTime.now();

  Map<String, dynamic>? _labelMappingKata;
  Map<String, dynamic>? _labelMappingAbjad;



  bool _isInitialized = false;

  // --- KONFIGURASI DIMENSI ---
  static const int sequenceLength = 30;
  static const int numFeaturesKata = 126;
  static const int numFeaturesAbjad = 126;

  Future<void> initialize() async {
    try {
      // 1. Load GRU
      _interpreterGRU = await Interpreter.fromAsset(
        'assets/models/bisindo_gru_v5.tflite',
        options: InterpreterOptions()..threads = 2,
      );

      // 2. Load 1D-CNN
      _interpreterCNN = await Interpreter.fromAsset(
        'assets/models/bisindo_cnn_v3.tflite',
        options: InterpreterOptions()..threads = 2,
      );

      final labelJsonKata = await rootBundle.loadString('assets/models/label_map_kata.json');
      _labelMappingKata = jsonDecode(labelJsonKata);

      // 3. Load Model Abjad
      _interpreterAbjad = await Interpreter.fromAsset(
        'assets/models/model_abjad_2_tangan.tflite',
        options: InterpreterOptions()..threads = 2,
      );

      final labelJsonAbjad = await rootBundle.loadString('assets/models/label_map_abjad.json');
      _labelMappingAbjad = jsonDecode(labelJsonAbjad);

      _isInitialized = true;
      print('✅ SISTEM SOFT VOTING ENSEMBLE (GRU v5 + CNN v3 + ABJAD) SIAP!');
    } catch (e) {
      print('❌ Gagal memuat model: $e');
      _isInitialized = false;
    }
  }

  // ==========================================================
  // 1. FUNGSI PREDIKSI KATA (HYBRID ENSEMBLE + HEURISTIC)
  // ==========================================================
  // ==========================================================
  // 1. FUNGSI PREDIKSI KATA (HYBRID ENSEMBLE + 2 JALUR VIP)
  // ==========================================================
 String? predictKata(List<List<double>> sequence) {
  if (!_isInitialized || _interpreterGRU == null || _interpreterCNN == null) {
    return null;
  }

  try {
    if (sequence.length != sequenceLength || sequence[0].length != numFeaturesKata) return null;

    var input = [sequence];
    int totalClassesKata = _labelMappingKata?.length ?? 41;

    var outputGRU = List.filled(1 * totalClassesKata, 0.0).reshape([1, totalClassesKata]);
    var outputCNN = List.filled(1 * totalClassesKata, 0.0).reshape([1, totalClassesKata]);

    // ⏱️ Ukur inference time kedua model
    final stopwatch = Stopwatch()..start();
_interpreterGRU!.run(input, outputGRU);
_interpreterCNN!.run(input, outputCNN);
stopwatch.stop();

_inferenceTimes.add(stopwatch.elapsedMilliseconds);
_kataCount++;
if (_kataCount % 10 == 0) {
  double avgInf = _inferenceTimes.reduce((a, b) => a + b) / _inferenceTimes.length;
  double avgFps = _kataCount / DateTime.now().difference(_kataStartTime).inMilliseconds * 1000;
  print("📊 KATA ($_kataCount x) — Inference: ${avgInf.toStringAsFixed(1)}ms | FPS: ${avgFps.toStringAsFixed(1)}");
}

    List<double> scoresGRU = List<double>.from(outputGRU[0]);
    List<double> scoresCNN = List<double>.from(outputCNN[0]);

    // 1. CEK JALUR VIP GRU
    int maxIdxGRU = scoresGRU.indexOf(scoresGRU.reduce((a, b) => a > b ? a : b));
    double confGRU = scoresGRU[maxIdxGRU];
    String kataGRU = _labelMappingKata?[maxIdxGRU.toString()] ?? '';

    List<String> zonaGRU = ['HABIS', 'NANTI', 'APA', 'BERAPA'];
    if (zonaGRU.contains(kataGRU) && confGRU >= 0.60) {
      print("🤖 JALUR KHUSUS GRU: '$kataGRU' (${(confGRU * 100).toStringAsFixed(1)}%)");
      return kataGRU;
    }

    // 2. CEK JALUR VIP CNN
    int maxIdxCNN = scoresCNN.indexOf(scoresCNN.reduce((a, b) => a > b ? a : b));
    double confCNN = scoresCNN[maxIdxCNN];
    String kataCNN = _labelMappingKata?[maxIdxCNN.toString()] ?? '';

    List<String> zonaCNN = ['QRIS', 'BETUL'];
    if (zonaCNN.contains(kataCNN) && confCNN >= 0.60) {
      print("🚀 JALUR KHUSUS CNN: '$kataCNN' (${(confCNN * 100).toStringAsFixed(1)}%)");
      return kataCNN;
    }

    // 3. SOFT VOTING 50/50
    List<double> scoresEnsemble = List.generate(
      totalClassesKata,
      (i) => (scoresGRU[i] + scoresCNN[i]) / 2.0,
    );

    int maxIdxEnsemble = scoresEnsemble.indexOf(
      scoresEnsemble.reduce((a, b) => a > b ? a : b),
    );
    double confidenceEnsemble = scoresEnsemble[maxIdxEnsemble];
    String predictedWordEnsemble = _labelMappingKata?[maxIdxEnsemble.toString()] ?? '';

    print("🤝 ENSEMBLE: $predictedWordEnsemble | Yakin: ${(confidenceEnsemble * 100).toStringAsFixed(1)}%");
    print("   └─ GRU: ${(scoresGRU[maxIdxEnsemble] * 100).toStringAsFixed(1)}% | CNN: ${(scoresCNN[maxIdxEnsemble] * 100).toStringAsFixed(1)}%");

    if (predictedWordEnsemble == 'QRIS') return null;

    if (predictedWordEnsemble.length == 1 && RegExp(r'^[A-Z]$').hasMatch(predictedWordEnsemble)) {
      return null;
    }

    return confidenceEnsemble >= 0.60 ? predictedWordEnsemble : null;

  } catch (e) {
    print('❌ Prediction Kata error: $e');
    return null;
  }
}

  // ==========================================================
  // 2. FUNGSI PREDIKSI ABJAD (STATIS - 1 FRAME) — tidak berubah
  // ==========================================================
  String? predictAbjad(List<double> frameFeatures) {
    if (!_isInitialized || _interpreterAbjad == null) return null;

    try {
      if (frameFeatures.length != numFeaturesAbjad) return null;

      var input = [frameFeatures];
      int totalClassesAbjad = _labelMappingAbjad!.length;
      var output = List.filled(1 * totalClassesAbjad, 0.0).reshape([1, totalClassesAbjad]);

     // Di predictAbjad, ganti bagian stopwatch:
      final stopwatch = Stopwatch()..start();
_interpreterAbjad!.run(input, output);
stopwatch.stop();

_inferenceTimesAbjad.add(stopwatch.elapsedMicroseconds);
_abjadCount++;
if (_abjadCount % 10 == 0) {
  double avgInf = _inferenceTimesAbjad.reduce((a, b) => a + b) / _inferenceTimesAbjad.length;
  double avgFps = _abjadCount / DateTime.now().difference(_abjadStartTime).inMilliseconds * 1000;
  print("📊 ABJAD ($_abjadCount x) — Inference: ${avgInf.toStringAsFixed(0)}µs | FPS: ${avgFps.toStringAsFixed(1)}");
}

      List<double> scores = List<double>.from(output[0]);
      int maxIdx = scores.indexOf(scores.reduce((a, b) => a > b ? a : b));
      double confidence = scores[maxIdx];
      String predicted = _labelMappingAbjad?[maxIdx.toString()] ?? '';

      return confidence >= 0.75 ? predicted : null;
    } catch (e) {
      print('❌ Prediction Abjad error: $e');
      return null;
    }
  }

  bool get isInitialized => _isInitialized;

  void dispose() {
    _interpreterGRU?.close();
    _interpreterCNN?.close();
    _interpreterAbjad?.close();
  }
}