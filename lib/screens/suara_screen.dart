import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../utils/app_theme.dart';
import '../services/history_service.dart';
import '../models/history_entry.dart';

enum MenuCategory { coffee, nonCoffee, pastries, snacks, cakes, meals, combo }

class MenuItem {
  final String name;
  final int price;
  final String? description;
  final MenuCategory category;
  final bool hotIce;
  final bool customizable;
  final String imagePath;
  final List<String> tags;

  const MenuItem({
    required this.name,
    required this.price,
    this.description,
    required this.category,
    this.hotIce = false,
    this.customizable = false,
    required this.imagePath,
    this.tags = const [],
  });
}

const List<MenuItem> kMenuItems = [
  MenuItem(
    name: 'Ice Black',
    price: 35000,
    category: MenuCategory.coffee,
    description: 'Espresso + Ice Water + Ice Cube',
    customizable: true,
    imagePath: 'assets/images/Ice Black.jpg',
    tags: ['Only Cold', 'Beans Options'],
  ),
  MenuItem(
    name: 'Hot Black',
    price: 35000,
    category: MenuCategory.coffee,
    description: 'Espresso + Hot Water',
    imagePath: 'assets/images/Hot Black.jpg',
    tags: ['Only Hot', 'Beans Options'],
  ),
  MenuItem(
    name: 'Ice Latte',
    price: 35000,
    category: MenuCategory.coffee,
    description: 'Espresso + Fresh Milk + Ice Cube',
    hotIce: true,
    customizable: true,
    imagePath: 'assets/images/Ice Latte.jpg',
    tags: ['Only Cold', 'Beans Options'],
  ),
  MenuItem(
    name: 'Hot Latte',
    price: 35000,
    category: MenuCategory.coffee,
    description: 'Espresso + Steamed Fresh Milk',
    hotIce: true,
    customizable: true,
    imagePath: 'assets/images/Hot Latte.jpg',
    tags: ['Only Hot', 'Beans Options'],
  ),
  MenuItem(
    name: 'Ice Aren',
    price: 35000,
    category: MenuCategory.coffee,
    description: 'Espresso + Fresh Milk + Palm Sugar + Ice Cube',
    hotIce: true,
    customizable: true,
    imagePath: 'assets/images/Ice Aren.jpg',
    tags: ['Only Cold', 'Beans Options'],
  ),
  MenuItem(
    name: 'Hot Aren',
    price: 35000,
    category: MenuCategory.coffee,
    description: 'Espresso + Steamed Fresh Milk + Palm Sugar',
    hotIce: true,
    customizable: true,
    imagePath: 'assets/images/Hot Aren.jpg',
    tags: ['Only Hot', 'Beans Options'],
  ),
  MenuItem(
    name: 'Espresso',
    price: 32000,
    category: MenuCategory.coffee,
    description: 'Espresso',
    hotIce: true,
    customizable: true,
    imagePath: 'assets/images/Espresso.jpg',
    tags: ['Beans Options'],
  ),
  MenuItem(
      name: 'Split',
      price: 40000,
      category: MenuCategory.coffee,
      imagePath: 'assets/images/Split.jpg',
      tags: ['Only Hot', 'Beans Options']),
  MenuItem(
    name: 'Hot Spanish',
    price: 35000,
    category: MenuCategory.coffee,
    hotIce: true,
    customizable: true,
    imagePath: 'assets/images/Hot Spanish.jpg',
    tags: ['Only Hot'],
  ),
  MenuItem(
    name: 'Ice Spanish',
    price: 35000,
    category: MenuCategory.coffee,
    customizable: true,
    imagePath: 'assets/images/Ice Spanish.jpg',
    tags: ['Only Cold'],
  ),
  MenuItem(
    name: 'Affogato',
    price: 40000,
    category: MenuCategory.coffee,
    customizable: true,
    imagePath: 'assets/images/Affogato.jpg',
  ),
  MenuItem(
    name: 'Hot Mocha',
    price: 45000,
    category: MenuCategory.coffee,
    customizable: true,
    imagePath: 'assets/images/Hot Mocha.jpg',
    tags: ['Only Hot'],
  ),
  MenuItem(
    name: 'Ice Mocha',
    price: 35000,
    category: MenuCategory.coffee,
    customizable: true,
    imagePath: 'assets/images/Ice Mocha.jpg',
    tags: ['Only Cold'],
  ),
  MenuItem(
    name: 'Piccolo',
    price: 35000,
    category: MenuCategory.coffee,
    customizable: true,
    imagePath: 'assets/images/Piccolo.png',
    tags: ['Only Cold', 'Beans Options'],
  ),
  MenuItem(
    name: 'Cappucino',
    price: 35000,
    category: MenuCategory.coffee,
    customizable: true,
    imagePath: 'assets/images/Cappuccino.png',
    tags: ['Only Hot', 'Beans Options'],
  ),
  MenuItem(
    name: 'Silent Coffee',
    price: 55000,
    category: MenuCategory.coffee,
    description:
        'Thick Signature cream on top of Dark Chocolate with Crispy Corn Flakes',
    customizable: true,
    imagePath: 'assets/images/Silent Coffee.png',
    tags: ['Only Cold', 'Signature'],
  ),
  MenuItem(
    name: 'Filter Coffee',
    price: 50000,
    category: MenuCategory.coffee,
    description: 'Ask our barista for beans options',
    customizable: true,
    imagePath: 'assets/images/Filter Coffee.png',
    tags: ['Beans Options'],
  ),

  // Non Coffee
  MenuItem(
    name: 'Hot Chocolate',
    price: 45000,
    category: MenuCategory.nonCoffee,
    customizable: true,
    hotIce: true,
    imagePath: 'assets/images/Hot Chocolate.jpg',
    tags: ['Only Hot'],
  ),
  MenuItem(
    name: 'Ice Chocolate',
    price: 45000,
    category: MenuCategory.nonCoffee,
    customizable: true,
    hotIce: false,
    imagePath: 'assets/images/Ice Chocolate.jpg',
    tags: ['Only Cold'],
  ),
  MenuItem(
    name: 'Hot Matcha',
    price: 45000,
    category: MenuCategory.nonCoffee,
    customizable: true,
    hotIce: true,
    imagePath: 'assets/images/Hot Matcha.jpg',
    tags: ['Only Hot'],
  ),
  MenuItem(
    name: 'Ice Matcha',
    price: 45000,
    category: MenuCategory.nonCoffee,
    customizable: false,
    hotIce: false,
    imagePath: 'assets/images/Ice Matcha.jpg',
    tags: ['Only Cold'],
  ),
  MenuItem(
    name: 'Ice Lychee Tea',
    price: 35000,
    category: MenuCategory.nonCoffee,
    customizable: false,
    hotIce: false,
    imagePath: 'assets/images/Ice Lychee Tea.jpg',
    tags: ['Only Cold'],
  ),
  MenuItem(
    name: 'Artisan Blend Tea',
    price: 35000,
    category: MenuCategory.nonCoffee,
    customizable: true,
    hotIce: false,
    imagePath: 'assets/images/Artisan Blend Tea.jpg',
    tags: ['Only Cold', 'Tea Selection'],
  ),
  MenuItem(
    name: 'Air Mineral',
    price: 12000,
    category: MenuCategory.nonCoffee,
    customizable: false,
    hotIce: false,
    imagePath: 'assets/images/Ar Mineral.jpg',
  ),
  MenuItem(
    name: 'Silent Choco',
    price: 55000,
    category: MenuCategory.nonCoffee,
    customizable: false,
    hotIce: false,
    description:
        'Thick Signature cream on top of Dark Chocolate with Crispy Corn Flakes',
    imagePath: 'assets/images/Silent Choco.png',
    tags: ['Only Cold', 'Signature'],
  ),
  MenuItem(
    name: 'Silent Matcha',
    price: 55000,
    category: MenuCategory.nonCoffee,
    customizable: false,
    hotIce: false,
    description:
        'Strawberry cream on top of pure ceremonial matcha with strawberry purea',
    imagePath: 'assets/images/Silent Matcha.png',
    tags: ['Only Cold', 'Signature'],
  ),

  // Pastries
  MenuItem(
    name: 'Butter Croissant',
    price: 24000,
    category: MenuCategory.pastries,
    imagePath: 'assets/images/Butter Croissant.png',
  ),
  MenuItem(
    name: 'Cinnamon Rolls',
    price: 26000,
    category: MenuCategory.pastries,
    imagePath: 'assets/images/Cinnamon Rolls.png',
  ),
  MenuItem(
    name: 'Chocolate Croissant',
    price: 26000,
    category: MenuCategory.pastries,
    imagePath: 'assets/images/Chocolate Croissant.png',
  ),
  MenuItem(
    name: 'Triple Cheese Croissant',
    price: 26000,
    category: MenuCategory.pastries,
    imagePath: 'assets/images/Triple Cheese Croissant.png',
  ),
  MenuItem(
    name: 'Peanut Choco Babka',
    price: 28000,
    category: MenuCategory.pastries,
    imagePath: 'assets/images/Peanut Choco Babka.png',
  ),
  MenuItem(
    name: 'Salmon En Croute',
    price: 45000,
    category: MenuCategory.pastries,
    imagePath: 'assets/images/Salmon En Croute.png',
  ),
  MenuItem(
    name: 'Lemon Pistachia Croissant',
    price: 28000,
    category: MenuCategory.pastries,
    imagePath: 'assets/images/Lemon Pistachio Croissant.png',
  ),

  // Snacks
  MenuItem(
    name: 'Baso Goreng',
    price: 35000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Baso Goreng.png',
  ),
  MenuItem(
    name: 'Krupuk Udang Bulat',
    price: 35000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Krupuk Udang Bulat.jpg',
  ),
  MenuItem(
    name: 'Kacang',
    price: 18000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Kacang.png',
  ),
  MenuItem(
    name: 'Krupuk Udang Stik',
    price: 35000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Krupuk Udang Stik.jpg',
  ),
  MenuItem(
    name: 'Kentang Goreng',
    price: 35000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Kentang Goreng.png',
  ),
  MenuItem(
    name: 'Pisang Goreng Kipas',
    price: 25000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Pisang Goreng Kipas.png',
  ),
  MenuItem(
    name: 'Kacang Atom',
    price: 25000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Kacang Atom.png',
  ),
  MenuItem(
    name: 'Kacang Polong',
    price: 25000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Kacang Polong.png',
  ),
  MenuItem(
    name: 'Kacang Telor',
    price: 22000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Kacang Telor.png',
  ),
  MenuItem(
    name: 'Soya Crispy',
    price: 22000,
    category: MenuCategory.snacks,
    imagePath: 'assets/images/Soya Crispy.png',
  ),

  // Cakes
  MenuItem(
    name: 'Basque Burnt Blueberry Cheesecake',
    price: 35000,
    category: MenuCategory.cakes,
    imagePath: 'assets/images/Burnt Blueberry Cheesecake.jpg',
  ),
  MenuItem(
    name: 'Burnt Chocolate Cheesecake',
    price: 35000,
    category: MenuCategory.cakes,
    imagePath: 'assets/images/BURNT CHOCOLATE CHEESECAKE.jpg',
  ),
  MenuItem(
    name: 'Pannacotta Milk Pudding',
    price: 26000,
    category: MenuCategory.cakes,
    imagePath: 'assets/images/PANNACOTTA.png',
  ),
  MenuItem(
    name: 'Tiramisu',
    price: 35000,
    category: MenuCategory.cakes,
    imagePath: 'assets/images/Tiramisu.png',
  ),
  MenuItem(
    name: 'Nastar Cake',
    price: 32000,
    category: MenuCategory.cakes,
    imagePath: 'assets/images/Nastar Cake.png',
  ),
  MenuItem(
    name: 'Fudgy Brownie Vanilla Ice Cream',
    price: 40000,
    category: MenuCategory.cakes,
    imagePath: 'assets/images/FUDGY BROWNIE VANILLA ICE CREAM.png',
  ),

  // Meals
  MenuItem(
    name: 'Beef Lasagna',
    price: 55000,
    category: MenuCategory.meals,
    imagePath: 'assets/images/Beef Lasagna.jpg',
    tags: ['250Gr'],
  ),
  MenuItem(
    name: 'Macaroni Beef Schotel',
    price: 35000,
    category: MenuCategory.meals,
    imagePath: 'assets/images/Beef Macaroni Schotel.jpg',
    tags: ['170Gr'],
  ),
  MenuItem(
    name: 'Spaghetti Brulee',
    price: 45000,
    category: MenuCategory.meals,
    imagePath: 'assets/images/SPAGHETTI BRULEE.png',
    tags: ['250Gr'],
  ),
  MenuItem(
    name: 'Mie Ayam Jamur Opa',
    price: 55000,
    category: MenuCategory.meals,
    imagePath: 'assets/images/MISOA AYAM JAMUR OPA.png',
    tags: ['250Gr'],
  ),

  // Combo
  MenuItem(
    name: 'Quiet Combo',
    price: 55000,
    category: MenuCategory.combo,
    description:
        '1 Coffee / Tea of your choice (Except Mocha & Filter Coffee) + 1 Basic Pastries',
    imagePath: 'assets/images/Quiet Combo.png',
  ),
  MenuItem(
    name: 'Silent Combo',
    price: 75000,
    category: MenuCategory.combo,
    description:
        '1 Coffee / Tea of your choice (Except Mocha & Filter Coffee) + Salmon / Lasagna / Spaghetti',
    imagePath: 'assets/images/Silent Combo.png',
  ),
];

class CustomChoices {
  String drink = 'ICE';
  String cup = 'FOR-HERE';
  String dairy = 'FRESH MILK';
  String sweetness = 'NORMAL';
  String ice = 'NORMAL';
}

class SuaraScreen extends StatefulWidget {
  const SuaraScreen({super.key});

  @override
  State<SuaraScreen> createState() => _SuaraScreenState();
}

class _SuaraScreenState extends State<SuaraScreen> {
  final SpeechToText _speech = SpeechToText();
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final ScrollController _scrollController = ScrollController();
  final Map<MenuCategory, GlobalKey> _categoryKeys = {
    for (var cat in MenuCategory.values) cat: GlobalKey(),
  };
  // Cache scroll offsets agar _onScroll tidak perlu layout lookup tiap frame
  final Map<MenuCategory, double> _categoryOffsets = {};

  bool _speechAvailable = false;
  bool _isListening = false;
  String _currentText = '';
  List<String> _sentences = [];

  // ── Continuous STT flags ────────────────────────────────────────────────────
  // _wantListening  : niat user — true = tetap aktif sampai user tekan Stop
  // _isStartingListen : guard supaya tidak double-start saat restart loop
  bool _wantListening = false;
  bool _isStartingListen = false;

  MenuCategory _selectedCategory = MenuCategory.coffee;
  final CustomChoices _choices = CustomChoices();

  final Color _goldColor = const Color(0xFFC49A45);
  final Color _blueColor = const Color(0xFF4A6FD4);

  bool _isManualScrolling = false;
  DateTime _lastScrollUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _scrollController.addListener(_onScroll);
  }

  // ── Speech init: pasang onStatus untuk auto-restart ─────────────────────────
  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onError: (e) {
        // Error (network blip, dll) → restart kalau user masih mau mendengarkan
        if (_wantListening && mounted) {
          Future.delayed(const Duration(milliseconds: 500), _restartIfNeeded);
        }
      },
      onStatus: (status) {
        if (!mounted) return;
        // 'done' / 'notListening' = engine berhenti (timeout silence Android)
        if (status == 'done' || status == 'notListening') {
          if (_wantListening) {
            // Restart otomatis setelah engine reset — gap ~250ms cukup untuk Android
            Future.delayed(const Duration(milliseconds: 250), _restartIfNeeded);
          } else {
            // User memang minta stop
            if (mounted) setState(() => _isListening = false);
          }
        }
      },
    );
    if (mounted) setState(() {});
  }

  // ── Guard: restart hanya jika semua kondisi aman ────────────────────────────
  Future<void> _restartIfNeeded() async {
    if (!mounted || !_wantListening || _isStartingListen || _speech.isListening) {
      return;
    }
    await _listenCore();
  }

  // ── Core listen session ─────────────────────────────────────────────────────
  Future<void> _listenCore() async {
    if (!mounted || _isStartingListen || _speech.isListening) return;
    _isStartingListen = true;
    try {
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          // Hanya update tampilan — TIDAK langsung append ke _sentences
          // supaya user bisa lihat real-time apa yang diucapkan
          setState(() {
            _currentText = result.recognizedWords;
            _textController.text = result.recognizedWords;
            // Cursor ke akhir teks
            _textController.selection = TextSelection.fromPosition(
              TextPosition(offset: _textController.text.length),
            );
          });
        },
        localeId: 'id_ID',
        cancelOnError: false,
        partialResults: true,
        listenMode: ListenMode.dictation, // Terbaik untuk kalimat panjang
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      );
    } finally {
      _isStartingListen = false;
    }
  }

  // ── Public: start (set intent → jalankan core) ──────────────────────────────
  void _startListening() async {
    if (!_speechAvailable) {
      _showSnackbar('Speech to text tidak tersedia');
      return;
    }
    if (_wantListening) return;
    _wantListening = true;
    setState(() => _isListening = true);
    await _listenCore();
  }

  // ── Public: stop (clear intent → engine stop) ───────────────────────────────
  void _stopListening() async {
    _wantListening = false;
    _isStartingListen = false;
    await _speech.stop();
    if (mounted) setState(() => _isListening = false);
  }

  // ── Scroll: debounced + offset cache (tidak ada findRenderObject tiap frame) ─
  void _buildOffsetCacheIfNeeded() {
    for (final cat in MenuCategory.values) {
      if (_categoryOffsets.containsKey(cat)) continue;
      final key = _categoryKeys[cat];
      if (key?.currentContext == null) continue;
      final box = key!.currentContext!.findRenderObject() as RenderBox?;
      if (box == null) continue;
      _categoryOffsets[cat] =
          _scrollController.offset + box.localToGlobal(Offset.zero).dy;
    }
  }

  void _onScroll() {
    if (_isManualScrolling) return;

    final now = DateTime.now();
    if (now.difference(_lastScrollUpdate).inMilliseconds < 80) return;

    _buildOffsetCacheIfNeeded();
    if (_categoryOffsets.isEmpty) return;

    final currentOffset = _scrollController.offset;
    MenuCategory? best;
    double bestDelta = double.infinity;

    for (final cat in MenuCategory.values) {
      final headerOffset = _categoryOffsets[cat];
      if (headerOffset == null) continue;
      final delta = currentOffset - headerOffset + 160;
      if (delta >= 0 && delta < bestDelta) {
        bestDelta = delta;
        best = cat;
      }
    }

    if (best != null && best != _selectedCategory) {
      _lastScrollUpdate = now;
      setState(() => _selectedCategory = best!);
    }
  }

  void _scrollToCategory(MenuCategory category) {
    _isManualScrolling = true;
    setState(() => _selectedCategory = category);

    final targetOffset = _categoryOffsets[category];
    if (targetOffset != null) {
      // Fast path: langsung animateTo tanpa layout lookup
      final scrollTo =
          (targetOffset - 64).clamp(0.0, _scrollController.position.maxScrollExtent);
      _scrollController
          .animateTo(scrollTo,
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic)
          .then((_) {
        _categoryOffsets.clear();
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) _isManualScrolling = false;
        });
      });
    } else {
      // Cache miss: fallback ke ensureVisible sekali, lalu cache terisi
      final key = _categoryKeys[category];
      if (key?.currentContext != null) {
        Scrollable.ensureVisible(
          key!.currentContext!,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          alignment: 0.0,
        ).then((_) {
          _categoryOffsets.clear();
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted) _isManualScrolling = false;
          });
        });
      } else {
        _isManualScrolling = false;
      }
    }
  }

  void _onSendCurrent() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _sentences.add(text);
      _textController.clear();
      _currentText = '';
      _focusNode.unfocus();
    });
  }

  void _onReset() {
    _stopListening();
    if (_sentences.isNotEmpty) _saveHistory();
    setState(() {
      _sentences = [];
      _currentText = '';
      _textController.clear();
      _focusNode.unfocus();
    });
  }

  Future<void> _saveHistory() async {
    await HistoryService.saveEntry(HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      sentences: List<String>.from(_sentences),
      mode: 'suara',
    ));
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.plusJakartaSans()),
      backgroundColor: AppTheme.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _onMenuItemTap(MenuItem item) {
    String order = item.name;
    if (item.hotIce) order = '${_choices.drink} $order';
    if (item.customizable) {
      final extras = <String>[];
      if (_choices.dairy != 'FRESH MILK') extras.add(_choices.dairy);
      if (_choices.sweetness != 'NORMAL') extras.add('${_choices.sweetness} SUGAR');
      if (_choices.ice != 'NORMAL' && _choices.drink == 'ICE') extras.add('${_choices.ice} ICE');
      if (extras.isNotEmpty) order += ' (${extras.join(', ')})';
    }
    setState(() {
      _currentText = order;
      _textController.text = order;
    });
  }

  @override
  void dispose() {
    _wantListening = false;
    _isStartingListen = false;
    _speech.cancel();
    _textController.dispose();
    _focusNode.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 100),
        Expanded(
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildTopInputArea(),
                    _buildCustomChoices(),
                    const SizedBox(height: 20),
                    _buildMicButton(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyTabBarDelegate(
                  child: _buildCategoryTabs(),
                ),
              ),
              SliverToBoxAdapter(
                child: _buildMenuSections(),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopInputArea() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 4, bottom: 16),
      child: TextField(
        controller: _textController,
        focusNode: _focusNode,
        style: GoogleFonts.plusJakartaSans(
            fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        maxLines: null,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey.shade100,
          hintText: _isListening
              ? _speech.isListening
                  ? '● Mendengarkan...'
                  : '↻ Memulai ulang...'
              : 'Ketik pesanan atau tekan mic...',
          hintStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: _isListening
                ? (_speech.isListening ? Colors.green.shade600 : Colors.orange.shade600)
                : Colors.grey,
            fontStyle: FontStyle.italic,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: _isListening
                  ? (_speech.isListening ? Colors.green.shade400 : Colors.orange.shade300)
                  : Colors.grey.shade300,
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _blueColor, width: 1.5),
          ),
          suffixIcon: IconButton(
            icon: Icon(Icons.send_rounded, color: _blueColor),
            onPressed: _onSendCurrent,
          ),
        ),
        onChanged: (val) => _currentText = val,
        onSubmitted: (_) => _onSendCurrent(),
      ),
    );
  }

  Widget _buildMicButton() {
    return Column(
      children: [
        GestureDetector(
          onTap: _isListening ? _stopListening : _startListening,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 60,
            height: 60,
            decoration: BoxDecoration(
                color: _isListening
                    ? (_speech.isListening ? Colors.red : Colors.orange)
                    : _blueColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isListening ? Colors.red : _blueColor)
                        .withValues(alpha: 0.35),
                    blurRadius: 12,
                    spreadRadius: _isListening ? 3 : 0,
                    offset: const Offset(0, 4),
                  )
                ]),
            child: Icon(
              _isListening ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Status label di bawah tombol mic
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _isListening
              ? Text(
                  _speech.isListening ? 'Mendengarkan...' : 'Memulai ulang...',
                  key: ValueKey(_speech.isListening),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _speech.isListening
                        ? Colors.green.shade600
                        : Colors.orange.shade600,
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('idle')),
        ),
        if (_sentences.isNotEmpty) ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _onReset,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.history, size: 18),
                const SizedBox(width: 4),
                Text('Reset History',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600)),
              ],
            ),
          )
        ]
      ],
    );
  }

  Widget _buildCustomChoices() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _blueColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'CUSTOM CHOICES',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: _blueColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              _buildChoiceSection('DRINK CHOICES', [
                _staticPill('HOT', Icons.coffee_rounded, true, _goldColor),
                _staticPill('ICE', Icons.local_drink_rounded, false, _blueColor),
              ]),
              _buildChoiceSection('CUP CHOICES', [
                _staticPill('FOR-HERE', Icons.local_cafe_rounded, true, _goldColor),
                _staticPill('TO-GO', Icons.takeout_dining_rounded, false, _blueColor),
              ]),
              _buildChoiceSection('DAIRY CHOICES', [
                _staticPill('OATMILK', Icons.eco_rounded, true, _goldColor),
                _staticPill('FRESH MILK', Icons.water_drop_rounded, false, _blueColor),
              ]),
              _buildChoiceSection('SWEETNESS LEVEL', [
                _staticPill('NORMAL', null, true, _blueColor),
                _staticPill('LESS SUGAR', null, true, _blueColor),
                _staticPill('NO SUGAR', null, true, _blueColor),
              ]),
              _buildChoiceSection('ICE LEVEL', [
                _staticPill('NORMAL', null, true, _blueColor),
                _staticPill('LESS ICE', null, true, _blueColor),
                _staticPill('NO ICE', null, true, _blueColor),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceSection(String title, List<Widget> buttons) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Text(title,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: buttons
                .expand((w) => [w, const SizedBox(width: 12)])
                .toList()
              ..removeLast(),
          ),
        ],
      ),
    );
  }

  Widget _staticPill(String label, IconData? icon, bool isIconLeft, Color baseColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: baseColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: baseColor, width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null && isIconLeft) ...[
              Icon(icon, size: 16, color: baseColor),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: baseColor)),
            if (icon != null && !isIconLeft) ...[
              const SizedBox(width: 6),
              Icon(icon, size: 16, color: baseColor),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final tabs = [
      (MenuCategory.coffee, 'Coffee'),
      (MenuCategory.nonCoffee, 'Non Coffee'),
      (MenuCategory.pastries, 'Pastries'),
      (MenuCategory.snacks, 'Snacks'),
      (MenuCategory.cakes, 'Cakes'),
      (MenuCategory.meals, 'Meals'),
      (MenuCategory.combo, 'Combo'),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final selected = _selectedCategory == tabs[i].$1;
          return Center(
            child: GestureDetector(
              onTap: () => _scrollToCategory(tabs[i].$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? _blueColor : const Color(0xFFF4F7FC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tabs[i].$2,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuSections() {
    String getCategoryTitle(MenuCategory cat) {
      switch (cat) {
        case MenuCategory.coffee:      return 'Coffee';
        case MenuCategory.nonCoffee:   return 'Non Coffee';
        case MenuCategory.pastries:    return 'Pastries';
        case MenuCategory.snacks:      return 'Snacks';
        case MenuCategory.cakes:       return 'Cakes';
        case MenuCategory.meals:       return 'Meals';
        case MenuCategory.combo:       return 'Combo';
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Center(
          child: Text('OUR MENU',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _blueColor,
                  letterSpacing: 0.5)),
        ),
        const SizedBox(height: 8),
        ...MenuCategory.values.map((category) {
          final items = kMenuItems.where((m) => m.category == category).toList();
          if (items.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                key: _categoryKeys[category],
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 12),
                child: Text(getCategoryTitle(category),
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _blueColor)),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.78,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) => _buildMenuCard(items[i]),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildMenuCard(MenuItem item) {
    return GestureDetector(
      onTap: () => _onMenuItemTap(item),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF1F6FD),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: AspectRatio(
                aspectRatio: 1 / 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    item.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.fastfood_rounded,
                            color: Colors.grey, size: 36),
                      );
                    },
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(item.name,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black87),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(item.price / 1000).toStringAsFixed(0)}k',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF4A6FD4)),
                            ),
                          ],
                        ),
                        if (item.description != null) ...[
                          const SizedBox(height: 4),
                          Text(item.description!,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade600),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ],
                    ),
                    if (item.tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          children: item.tags.map((tag) => _renderTag(tag)).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label, IconData? icon, Color textColor, Color bgColor) {
    return Container(
      margin: const EdgeInsets.only(top: 8, right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: textColor), const SizedBox(width: 4)],
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 10, fontWeight: FontWeight.w900, color: textColor)),
        ],
      ),
    );
  }

  Widget _renderTag(String tag) {
    switch (tag) {
      case 'Only Cold':
        return _buildTag('Only Cold', Icons.ac_unit_rounded, Colors.blue.shade700, Colors.blue.shade50);
      case 'Only Hot':
        return _buildTag('Only Hot', Icons.local_cafe_rounded, Colors.red.shade600, Colors.red.shade50);
      case 'Beans Options':
        return _buildTag('Beans Options', Icons.eco_rounded, Colors.orange.shade600, Colors.orange.shade50);
      case 'Signature':
        return _buildTag('Signature', Icons.star_rounded, Colors.purple.shade600, Colors.purple.shade50);
      case 'Tea Selection':
        return _buildTag('Tea Selection', Icons.emoji_food_beverage_rounded,
            Colors.green.shade700, const Color.fromARGB(255, 164, 231, 170));
      case '250Gr':
        return _buildTag('250Gr', Icons.scale_rounded, Colors.brown.shade600, Colors.brown.shade50);
      case '170Gr':
        return _buildTag('170Gr', Icons.scale_rounded, Colors.brown.shade600, Colors.brown.shade50);
      default:
        return _buildTag(tag, null, Colors.grey.shade700, Colors.grey.shade200);
    }
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _StickyTabBarDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: child,
    );
  }

  @override
  double get maxExtent => 64.0;
  @override
  double get minExtent => 64.0;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}