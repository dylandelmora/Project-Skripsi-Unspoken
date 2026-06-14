import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../services/gemini_service.dart';

// Template pesan yang sering dipakai barista
const List<String> kTemplateMessages = [
  'Halo, Selamat Datang!',
  'Mau pesan apa?',
  'Sebentar ya',
  'Maaf, stok habis',
  'Mau minum di sini atau bawa pulang?',
  'Total pesanannya',
  'Terima kasih!',
  'Silakan tunggu',
];

class ResultPanel extends StatefulWidget {
  final List<String> sentences;
  final VoidCallback onNext;
  final VoidCallback onReset;
  final bool isListening;
  final bool showTemplates; // true di mode isyarat, false di mode suara

  const ResultPanel({
    super.key,
    required this.sentences,
    required this.onNext,
    required this.onReset,
    this.isListening = false,
    this.showTemplates = false,
  });

  @override
  State<ResultPanel> createState() => _ResultPanelState();
}

class _ResultPanelState extends State<ResultPanel> {
  String? _translatedText;
  bool _isTranslating = false;

  @override
  void didUpdateWidget(ResultPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sentences != widget.sentences) {
      setState(() => _translatedText = null);
    }
  }

  Future<void> _translate() async {
    if (widget.sentences.isEmpty) return;
    final allWords = widget.sentences.join(' ');
    setState(() => _isTranslating = true);
    final result = await GeminiService.transformToSentence(allWords);
    if (mounted) {
      setState(() {
        _translatedText = result;
        _isTranslating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.resultBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header "Hasil" ──
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Center(
              child: Text(
                'Hasil',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),

          // ── Daftar kalimat hasil deteksi ──
          Expanded(
            child: widget.sentences.isEmpty
                ? Center(
                    child: Text(
                      widget.isListening
                          ? 'Sedang mendengarkan...'
                          : 'Mulai isyarat untuk memulai',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    children: [
                      // Kalimat-1, Kalimat-2, dst
                      ...widget.sentences.asMap().entries.map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kalimat-${e.key + 1}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.kalimatColor,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  e.value,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          )),

                      // Hasil terjemahan Gemini
                      if (_translatedText != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppTheme.primary.withValues(alpha: 0.25)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.auto_awesome_rounded,
                                    size: 14, color: AppTheme.primary),
                                const SizedBox(width: 6),
                                Text(
                                  'Kalimat lengkap',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ]),
                              const SizedBox(height: 8),
                              Text(
                                _translatedText!,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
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
                                width: 16, height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppTheme.primary),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Memproses kalimat...',
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),

          // ── Tombol Template (hanya di mode isyarat) ──
          if (widget.showTemplates) _buildTemplateButtons(),

          // ── Tombol Next / Terjemahkan / Reset ──
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildActionButton(
                    label: 'Next',
                    onTap: widget.onNext,
                    filled: true),
                const SizedBox(width: 10),
                if (widget.sentences.isNotEmpty) ...[
                  _buildActionButton(
                    label: _translatedText != null ? '✨ Ulang' : '✨ AI',
                    onTap: _isTranslating ? () {} : _translate,
                    filled: true,
                    color: const Color(0xFF7C3AED),
                  ),
                  const SizedBox(width: 10),
                ],
                _buildActionButton(
                    label: 'Reset',
                    onTap: widget.onReset,
                    filled: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tombol-tombol template pesan barista
  Widget _buildTemplateButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Text(
            'Template Pesan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: kTemplateMessages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              return GestureDetector(
                onTap: () {
                  // Tambahkan template ke sentences melalui onNext
                  // Caranya: inject teks ke sentences lewat callback khusus
                  // Untuk sekarang kita trigger lewat addTemplate callback
                  // yang di-wire di isyarat_screen
                  _onTemplateTap(kTemplateMessages[i]);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.3), width: 1),
                  ),
                  child: Text(
                    kTemplateMessages[i],
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // Callback ketika template ditekan — akan di-override dari luar
  void _onTemplateTap(String message) {
    // Panggil onAddTemplate jika tersedia
    if (onAddTemplate != null) onAddTemplate!(message);
  }

  // Akan di-set dari IsyaratScreen
  void Function(String)? onAddTemplate;

  Widget _buildActionButton({
    required String label,
    required VoidCallback onTap,
    required bool filled,
    Color? color,
  }) {
    final btnColor = color ?? AppTheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
        decoration: BoxDecoration(
          color: filled ? btnColor : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
          border: filled
              ? null
              : Border.all(color: btnColor.withValues(alpha: 0.5), width: 1.5),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: filled ? Colors.white : btnColor,
          ),
        ),
      ),
    );
  }
}
