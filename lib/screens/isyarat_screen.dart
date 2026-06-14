import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../services/bisindo_classifier.dart';
import '../services/gemini_service.dart';
import '../services/history_service.dart';
import '../models/history_entry.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../screens/hand_painter.dart';

class IsyaratScreen extends StatefulWidget {
  final CameraController cameraController;
  const IsyaratScreen({super.key, required this.cameraController});

  @override
  State<IsyaratScreen> createState() => _IsyaratScreenState();
}

class _IsyaratScreenState extends State<IsyaratScreen> {
  final BisindoClassifier _classifier = BisindoClassifier();
  HandLandmarkerPlugin? _handLandmarker;

int _fpsCounter = 0;
int _displayFps = 0;
DateTime _fpsTimer = DateTime.now();

// Prediction counter untuk rata-rata FPS
int _predictionCount = 0;
final List<int> _fpsSamples = [];
DateTime _lastPredictionTime = DateTime.now();

  bool _isDetecting = false;
  bool _isProcessing = false;

  List<String> _sentences = [];
  String _currentWords = '';
  String? _lastPrediction;
  int _sameWordCount = 0;
  String _statusText = 'Tekan mulai untuk mendeteksi bahasa isyarat';

  // ✅ PENGATURAN MODE UI
  bool _isAbjadMode = false; // Mode Default adalah Kata

  // ✅ BUFFER KHUSUS KATA
  final List<List<double>> _landmarkBuffer = [];
  static const int _bufferSize = 30;
  static const int _confirmFrames = 5;

  // ✅ BUFFER KHUSUS ABJAD (Voting System)
  final List<String> _abjadVoteBuffer = [];
  static const int _abjadVoteLimit = 12; // Diperketat ke 12 frame

  String? _lastAddedWord;
  bool _wasLastAddedAbjad = false; // Menandai apakah input terakhir adalah ejaan abjad
  List<double>? _currentLandmarks;
  int _frameCounter = 0;

  DateTime _lastWordTime = DateTime.now();
  static const int _cooldownMs = 1500;

  DateTime _lastFrameTime = DateTime.now();
  static const int _frameIntervalMs = 33; // ~30 FPS

  @override
  void initState() {
    super.initState();
    _initAI();
  }

  Future<void> _initAI() async {
    await _classifier.initialize();
    await _initHandLandmarker();
  }

  Future<void> _initHandLandmarker() async {
    try {
      _handLandmarker = HandLandmarkerPlugin.create(
        numHands: 2,
        minHandDetectionConfidence: 0.5,
      );
    } catch (e) {
      print('HandLandmarker error: $e');
    }
  }

  void _startDetection() {
    if (!_classifier.isInitialized) {
      _showSnackbar('Model AI belum siap');
      return;
    }
    if (_handLandmarker == null) {
      _showSnackbar('Hand detector belum siap');
      return;
    }
    if (mounted) {
      setState(() {
        _isDetecting = true;
        _currentLandmarks = null;
        _statusText =
            _isAbjadMode ? 'Mode Eja Abjad (A-Z)' : 'Mode Kata (Dinamis)';
      });
    }

        widget.cameraController.startImageStream((CameraImage image) async {
      // ⏱️ FPS COUNTER
      _fpsCounter++;
      final nowFps = DateTime.now();
      if (nowFps.difference(_fpsTimer).inMilliseconds >= 1000) {
        _displayFps = _fpsCounter;
        print("📷 FPS: $_displayFps");
        _fpsCounter = 0;
        _fpsTimer = nowFps;
      }

      if (_isProcessing || !_isDetecting) return;

      final now = DateTime.now();
      if (now.difference(_lastFrameTime).inMilliseconds < _frameIntervalMs) {
        return;
      }
      _lastFrameTime = now;

      _isProcessing = true;
      await _processFrame(image);
      _isProcessing = false;
    });
  }

  void _stopDetection() {
    widget.cameraController.stopImageStream();
    _landmarkBuffer.clear();
    _abjadVoteBuffer.clear();
    _lastPrediction = null;
    _sameWordCount = 0;
    _frameCounter = 0;
    if (mounted) {
      setState(() {
        _isDetecting = false;
        _statusText = 'Mulai isyarat untuk memulai';
      });
    }
  }

  Future<void> _processFrame(CameraImage image) async {
    try {
      final results = _handLandmarker!
          .detect(image, widget.cameraController.description.sensorOrientation);

      if (!mounted || !_isDetecting) return;

      // ---------------------------------------------------------
      // JALUR 1: MODE ABJAD AKTIF (1 Tangan, 63 Fitur, MLP Model)
      // ---------------------------------------------------------
if (_isAbjadMode) {
  if (results.isNotEmpty) {
    // Pisahkan tangan kiri & kanan berdasarkan posisi X (sama dengan mode kata)
    List<double> hand1Features = List.filled(63, 0.0);
    List<double> hand2Features = List.filled(63, 0.0);
    List<double> rawUI1 = List.filled(63, 0.0);
    List<double> rawUI2 = List.filled(63, 0.0);

    // Helper: normalisasi 1 tangan
    // ✅ PERBAIKAN — Pakai tipe eksplisit
List<double> normalizeHand(List<dynamic> handLandmarks) {
  var wrist = handLandmarks[0];
  var midMcp = handLandmarks[9];
  double dx = midMcp.x - wrist.x;
  double dy = midMcp.y - wrist.y;
  double dz = midMcp.z - wrist.z;
  double refDist = sqrt(dx * dx + dy * dy + dz * dz);
  if (refDist < 1e-6) refDist = 1.0;

  List<double> features = [];
  for (var lm in handLandmarks) {
    features.addAll([
      (lm.x - wrist.x) / refDist,
      (lm.y - wrist.y) / refDist,
      (lm.z - wrist.z) / refDist,
    ]);
  }
  return features;
}

List<double> getRaw(List<dynamic> handLandmarks) {
  List<double> raw = [];
  for (var lm in handLandmarks) raw.addAll([lm.x, lm.y, lm.z]);
  return raw;
}

    if (results.length == 1) {
      // Satu tangan — tentukan kiri/kanan dari posisi X
      double xHand = results[0].landmarks[0].x;
      if (xHand < 0.5) {
        hand1Features = normalizeHand(results[0].landmarks); // kanan
        rawUI1 = getRaw(results[0].landmarks);
      } else {
        hand2Features = normalizeHand(results[0].landmarks); // kiri
        rawUI2 = getRaw(results[0].landmarks);
      }
    } else if (results.length == 2) {
      double xHand0 = results[0].landmarks[0].x;
      double xHand1 = results[1].landmarks[0].x;
      if (xHand0 < xHand1) {
        // hand0 lebih kiri di layar = tangan kanan user
        hand1Features = normalizeHand(results[0].landmarks); // kanan
        hand2Features = normalizeHand(results[1].landmarks); // kiri
        rawUI1 = getRaw(results[0].landmarks);
        rawUI2 = getRaw(results[1].landmarks);
      } else {
        hand1Features = normalizeHand(results[1].landmarks); // kanan
        hand2Features = normalizeHand(results[0].landmarks); // kiri
        rawUI1 = getRaw(results[1].landmarks);
        rawUI2 = getRaw(results[0].landmarks);
      }
    }

    // 126 fitur = tangan kanan + tangan kiri (sesuai urutan saat training!)
    List<double> abjadFeatures = [...hand2Features, ...hand1Features];
    List<double> rawUI = [...rawUI1, ...rawUI2];

    setState(() => _currentLandmarks = rawUI);

    String? predLetter = _classifier.predictAbjad(abjadFeatures);
    // ... sisa kode voting tetap sama
          if (predLetter != null) {
            _abjadVoteBuffer.add(predLetter);
            if (_abjadVoteBuffer.length > _abjadVoteLimit) {
              _abjadVoteBuffer.removeAt(0);
            }

            int voteCount =
                _abjadVoteBuffer.where((l) => l == predLetter).length;
            // Voting diperketat: Butuh 10 frame sepakat dari 12
            if (voteCount >= 10) {
              // UBAH: Waktu tunggu (cooldown) dinaikkan sedikit ke 1200 ms (1,2 detik)
              // agar tidak terlalu cepat mencetak huruf ganda saat tangan diam
              if (DateTime.now().difference(_lastWordTime).inMilliseconds >
                  1200) {
                _addWord(predLetter);
                _lastWordTime = DateTime.now();
                _abjadVoteBuffer.clear();
              }
            }
          }
        } else {
          setState(() => _currentLandmarks = null);
          _abjadVoteBuffer.clear();
        }
        return; 
      }

      // ---------------------------------------------------------
      // JALUR 2: MODE KATA AKTIF (2 Tangan, 126 Fitur, BiGRU Model)
      // ---------------------------------------------------------
      List<double> leftHand = List.filled(63, 0.0);
      List<double> rightHand = List.filled(63, 0.0);
      List<double> rawLeft = List.filled(63, 0.0);
      List<double> rawRight = List.filled(63, 0.0);

      if (results.length == 2) {
        double xHand0 = results[0].landmarks[0].x;
        double xHand1 = results[1].landmarks[0].x;

        double pX0 = results[0].landmarks[0].x;
        double pY0 = results[0].landmarks[0].y;
        double pZ0 = results[0].landmarks[0].z;
        List<double> flat0 = [];
        List<double> raw0 = [];
        for (final lm in results[0].landmarks) {
          flat0.addAll([lm.x - pX0, lm.y - pY0, lm.z - pZ0]);
          raw0.addAll([lm.x, lm.y, lm.z]);
        }

        double pX1 = results[1].landmarks[0].x;
        double pY1 = results[1].landmarks[0].y;
        double pZ1 = results[1].landmarks[0].z;
        List<double> flat1 = [];
        List<double> raw1 = [];
        for (final lm in results[1].landmarks) {
          flat1.addAll([lm.x - pX1, lm.y - pY1, lm.z - pZ1]);
          raw1.addAll([lm.x, lm.y, lm.z]);
        }

        if (xHand0 < xHand1) {
          rightHand = flat0;
          leftHand = flat1;
          rawRight = raw0;
          rawLeft = raw1;
        } else {
          rightHand = flat1;
          leftHand = flat0;
          rawRight = raw1;
          rawLeft = raw0;
        }
      } else if (results.length == 1) {
        double pX = results[0].landmarks[0].x;
        double pY = results[0].landmarks[0].y;
        double pZ = results[0].landmarks[0].z;
        List<double> flat = [];
        List<double> raw = [];
        for (final lm in results[0].landmarks) {
          flat.addAll([lm.x - pX, lm.y - pY, lm.z - pZ]);
          raw.addAll([lm.x, lm.y, lm.z]);
        }

        double xHand = results[0].landmarks[0].x;
        if (xHand < 0.5) {
          rightHand = flat;
          rawRight = raw;
        } else {
          leftHand = flat;
          rawLeft = raw;
        }
      }

      var frameFinal = [...leftHand, ...rightHand];
      var frameRaw = [...rawLeft, ...rawRight];

      if (frameRaw[0] != 0.0 || frameRaw[63] != 0.0) {
        setState(() => _currentLandmarks = frameRaw);
      } else {
        setState(() => _currentLandmarks = null);
      }

      _landmarkBuffer.add(frameFinal);
      if (_landmarkBuffer.length > _bufferSize) _landmarkBuffer.removeAt(0);

      _frameCounter++;
      if (_frameCounter < 5) return;

      if (_landmarkBuffer.length == _bufferSize && _frameCounter % 3 == 0) {
        _tryPredictKata();
      }

      setState(() {
        _statusText = results.isNotEmpty
            ? '✋ ${results.length} tangan terdeteksi'
            : 'Arahkan tangan ke kamera...';
      });
    } catch (e) {
      print('Frame error: $e');
    }
  }

  void _tryPredictKata() {
    if (DateTime.now().difference(_lastWordTime).inMilliseconds < _cooldownMs) {
      return;
    }
    if (!_hasSignificantMotion(_landmarkBuffer)) {
      _sameWordCount = 0;
      return;
    }

    final prediction = _classifier.predictKata(List.from(_landmarkBuffer));
    if (prediction == null) return;

    if (prediction == _lastPrediction) {
      _sameWordCount++;
      if (_sameWordCount >= _confirmFrames) {
        _addWord(prediction);
        _sameWordCount = 0;
        _lastPrediction = null;
        _landmarkBuffer.clear();
        _lastWordTime = DateTime.now();
      }
    } else {
      _lastPrediction = prediction;
      _sameWordCount = 1;
    }
  }

  bool _hasSignificantMotion(List<List<double>> buffer) {
    if (buffer.length < 10) return false;
    final early = buffer.sublist(0, 10);
    final late = buffer.sublist(buffer.length - 10);
    double totalDiff = 0;
    for (int i = 0; i < 10; i++) {
      for (int j = 0; j < 126; j++) {
        totalDiff += (early[i][j] - late[i][j]).abs();
      }
    }
    return (totalDiff / (10 * 126)) > 0.001;
  }

  void _addWord(String word) {
  if (word == _lastAddedWord && !_isAbjadMode) return;

  // ⏱️ Hitung FPS antar prediksi
  final now = DateTime.now();
  final gapMs = now.difference(_lastPredictionTime).inMilliseconds;
  if (gapMs > 0 && gapMs < 5000) { // filter gap yang tidak wajar
    _fpsSamples.add(gapMs);
  }
  _lastPredictionTime = now;
  _predictionCount++;

  if (_predictionCount % 10 == 0 && _fpsSamples.isNotEmpty) {
    double avgGapMs = _fpsSamples.reduce((a, b) => a + b) / _fpsSamples.length;
    double avgFps = 1000 / avgGapMs;
    print("📷 Avg FPS antar prediksi (${_predictionCount}x campuran): ${avgFps.toStringAsFixed(1)} FPS");
    print("   └─ Avg gap antar prediksi: ${avgGapMs.toStringAsFixed(0)}ms");
  }

  // ... sisa kode _addWord yang sudah ada tetap sama
  _lastAddedWord = word;
  if (mounted) {
    setState(() {
      if (_isAbjadMode) {
        if (_currentWords.isNotEmpty && !_wasLastAddedAbjad) {
          _currentWords = '$_currentWords $word';
        } else {
          _currentWords = _currentWords + word;
        }
        _wasLastAddedAbjad = true;
      } else {
        _currentWords = _currentWords.isEmpty ? word : '$_currentWords $word';
        _wasLastAddedAbjad = false;
      }
      _statusText = '📝 "$word" terdeteksi!';
    });
  }
}

  void _onNext() {
    if (_currentWords.trim().isEmpty) return;
    if (mounted) {
      setState(() {
        _sentences.add(_currentWords.trim());
        _currentWords = '';
        _lastAddedWord = null;
        _wasLastAddedAbjad = false; // Reset penanda
      });
    }
  }

  void _onReset() {
    _stopDetection();
    if (_sentences.isNotEmpty) _saveHistory();
    if (mounted) {
      setState(() {
        _sentences = [];
        _currentWords = '';
        _lastAddedWord = null;
        _wasLastAddedAbjad = false; // Reset penanda
      });
    }
  }

  Future<void> _saveHistory() async {
    final all = List<String>.from(_sentences);
    if (_currentWords.isNotEmpty) all.add(_currentWords);
    await HistoryService.saveEntry(HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      sentences: all,
      mode: 'isyarat',
    ));
  }

  void _showSnackbar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.plusJakartaSans()),
      backgroundColor: AppTheme.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  void dispose() {
    _stopDetection();
    _classifier.dispose();
    _handLandmarker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final allSentences = List<String>.from(_sentences);
    if (_currentWords.isNotEmpty) allSentences.add(_currentWords);

    return Column(
      children: [
        SizedBox(
          height: screenHeight * 0.58,
          width: double.infinity,
          child: Stack(
            children: [
              ClipRect(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: widget.cameraController.value.aspectRatio,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CameraPreview(widget.cameraController),
                        if (_isDetecting && _currentLandmarks != null)
                          Positioned.fill(
                            child: CustomPaint(
                              painter: HandLandmarkPainter(
                                  landmarks126: _currentLandmarks!),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              if (_isDetecting)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text('LIVE',
                            style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),

              // --- UI TOGGLE MODE KATA / ABJAD ---
              Positioned(
                top: 80,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (!_isAbjadMode) return;
                              setState(() {
                                _isAbjadMode = false;
                                _statusText = 'Mode Kata';
                                _landmarkBuffer.clear();
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: !_isAbjadMode
                                    ? AppTheme.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text('KATA',
                                  style: GoogleFonts.plusJakartaSans(
                                      color: !_isAbjadMode
                                          ? Colors.white
                                          : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              if (_isAbjadMode) return;
                              setState(() {
                                _isAbjadMode = true;
                                _statusText = 'Mode Abjad (A-Z)';
                                _abjadVoteBuffer.clear();
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: _isAbjadMode
                                    ? const Color(0xFFE11D48)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text('ABJAD',
                                  style: GoogleFonts.plusJakartaSans(
                                      color: _isAbjadMode
                                          ? Colors.white
                                          : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // -----------------------------------

              Positioned(
                bottom: _currentWords.isNotEmpty ? 68 : 16,
                left: 16,
                right: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_statusText,
                      style: GoogleFonts.plusJakartaSans(
                          color: Colors.white, fontSize: 13),
                      textAlign: TextAlign.center),
                ),
              ),

              if (_currentWords.isNotEmpty)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(_currentWords,
                        style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center),
                  ),
                ),

              Positioned(
                top: 16,
                left: 16,
                child: GestureDetector(
                  onTap: _isDetecting ? _stopDetection : _startDetection,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _isDetecting
                          ? Colors.red.withOpacity(0.85)
                          : AppTheme.primary.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                            _isDetecting
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 18),
                        const SizedBox(width: 6),
                        Text(_isDetecting ? 'Stop' : 'Mulai',
                            style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _IsyaratResultPanel(
            sentences: allSentences,
            onNext: _onNext,
            onReset: _onReset,
            onStopDetection: _stopDetection,
            onResetAfterModal: _onReset,
          ),
        ),
      ],
    );
  }
}

// Panel hasil khusus mode isyarat
class _IsyaratResultPanel extends StatefulWidget {
  final List<String> sentences;
  final VoidCallback onNext;
  final VoidCallback onReset;
  final VoidCallback onStopDetection;   // ← stop kamera saat LLM ditekan
  final VoidCallback onResetAfterModal; // ← reset sesi setelah modal ditutup

  const _IsyaratResultPanel({
    required this.sentences,
    required this.onNext,
    required this.onReset,
    required this.onStopDetection,
    required this.onResetAfterModal,
  });

  @override
  State<_IsyaratResultPanel> createState() => _IsyaratResultPanelState();
}

class _IsyaratResultPanelState extends State<_IsyaratResultPanel> {
  String? _translatedText;
  bool _isTranslating = false;

  @override
  void didUpdateWidget(_IsyaratResultPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sentences != widget.sentences) {
      setState(() => _translatedText = null);
    }
  }

  Future<void> _translate() async {
    if (widget.sentences.isEmpty) return;

    // Stop deteksi otomatis saat barista menekan Buat Kalimat
    widget.onStopDetection();

    setState(() => _isTranslating = true);
    final result =
        await GeminiService.transformToSentence(widget.sentences.join(' '));
    if (mounted) {
      setState(() {
        _translatedText = result;
        _isTranslating = false;
      });
      // Otomatis tampilkan modal customer setelah AI selesai
      if (result != null && result.isNotEmpty) {
        _showCustomerModal(result);
      }
    }
  }

  void _showCustomerModal(String message) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                // Header bar barista — kecil, tidak mencolok
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Label "Untuk Customer" — kecil saja
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.person_outline_rounded,
                                size: 13, color: AppTheme.primary),
                            const SizedBox(width: 4),
                            Text('Untuk Customer',
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primary)),
                          ],
                        ),
                      ),
                      // Tombol tutup — hanya barista yang tahu ini
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onResetAfterModal();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close_rounded,
                              size: 18, color: Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                ),

                // Konten utama — pesan besar di tengah
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Ikon dekoratif
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.chat_bubble_outline_rounded,
                                size: 30, color: AppTheme.primary),
                          ),
                          const SizedBox(height: 32),

                          // Pesan utama — BESAR & JELAS
                          Text(
                            message,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1A1A2E),
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Footer — tombol tutup yang lebih jelas untuk barista
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
                  child: SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onResetAfterModal();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text('Tutup',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white),
                            textAlign: TextAlign.center),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Center(
              child: Text('Hasil',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
            ),
          ),
          Expanded(
            child: widget.sentences.isEmpty
                ? Center(
                    child: Text('Tekan mulai untuk mendeteksi bahasa isyarat',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 13, color: AppTheme.textSecondary)),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    children: [
                      ...widget.sentences.asMap().entries.map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Kalimat-${e.key + 1}',
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.kalimatColor)),
                                const SizedBox(height: 3),
                                Text(e.value,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.textPrimary)),
                              ],
                            ),
                          )),
                      if (_translatedText != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.07),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppTheme.primary.withOpacity(0.25)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.auto_awesome_rounded,
                                    size: 14, color: AppTheme.primary),
                                const SizedBox(width: 6),
                                Text('Kalimat lengkap',
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primary)),
                              ]),
                              const SizedBox(height: 8),
                              Text(_translatedText!,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary)),
                            ],
                          ),
                        ),
                      ],
                      if (_isTranslating)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: AppTheme.primary)),
                              const SizedBox(width: 10),
                              Text('Memproses...',
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: AppTheme.textSecondary)),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          // KOMPONEN TEMPLATE PESAN SUDAH SEPENUHNYA DIHAPUS DARI SINI
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), // Margin disesuaikan agar proporsional
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _btn('Tambah', widget.onNext, true), // ⬅️ SUDAH DIGANTI
                const SizedBox(width: 10),
                if (widget.sentences.isNotEmpty) ...[
                  _btn(
                    _translatedText != null ? 'Ulangi AI' : 'Buat Kalimat',
                    _isTranslating ? () {} : _translate,
                    true,
                    color: const Color(0xFF7C3AED),
                  ),
                  const SizedBox(width: 10),
                  if (_translatedText != null) ...[
                    _btn(
                      'Tunjukkan',
                      () => _showCustomerModal(_translatedText!),
                      true,
                      icon: Icons.visibility_rounded,
                    ),
                    const SizedBox(width: 10),
                  ],
                ],
                _btn('Reset', widget.onReset, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(String label, VoidCallback onTap, bool filled,
      {Color? color, IconData? icon}) {
    final c = color ?? AppTheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        decoration: BoxDecoration(
          color: filled ? c : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
          border:
              filled ? null : Border.all(color: c.withOpacity(0.5), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: filled ? Colors.white : c),
              const SizedBox(width: 5),
            ],
            Text(label,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: filled ? Colors.white : c)),
          ],
        ),
      ),
    );
  }
}