import 'dart:io'; 
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../utils/app_theme.dart';
import '../widgets/mode_toggle.dart';
import 'isyarat_screen.dart';
import 'suara_screen.dart';
import 'history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _isIsyarat = true;
  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;
  bool _cameraReady = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;

      final camera = _cameras.length > 1 ? _cameras[1] : _cameras[0];

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        // ✅ BUAT DINAMIS AGAR AMAN UNTUK ANDROID & IOS
        imageFormatGroup: Platform.isAndroid 
            ? ImageFormatGroup.yuv420 
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();

      if (mounted) setState(() => _cameraReady = true);
    } catch (e) {
      print('Camera init error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isIsyarat ? Colors.black : Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Kedua screen selalu ada di tree, cukup sembunyikan ──
            // IsyaratScreen selalu di-render supaya kamera tidak restart
            Offstage(
              offstage: !_isIsyarat,
              child: _cameraReady && _cameraController != null
                  ? IsyaratScreen(
                      key: const ValueKey('isyarat'),
                      cameraController: _cameraController!,
                    )
                  : const SizedBox.shrink(),
            ),

            // SuaraScreen selalu di-render juga
            Offstage(
              offstage: _isIsyarat,
              child: const SuaraScreen(key: ValueKey('suara')),
            ),

            // Toggle di tengah atas
            Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: Center(
                child: ModeToggle(
                  isIsyarat: _isIsyarat,
                  onToggle: () => setState(() => _isIsyarat = !_isIsyarat),
                ),
              ),
            ),
            

            // Tombol history
            Positioned(
              top: 12,
              right: 16,
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.history_rounded,
                    color: AppTheme.primary,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}