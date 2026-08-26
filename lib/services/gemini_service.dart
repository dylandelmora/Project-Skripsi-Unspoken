import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  // 🔑 Ambil API Key Groq secara aman dari file .env
  static String get _groqApiKey => dotenv.env['GROQ_API_KEY'] ?? '';

  static const String _groqApiUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  // 🔴 Model Qwen 27B dari daftar limit aktif Groq kamu
  static const String _selectedModel = 'qwen/qwen3.8-27b';

  // 1. Data Dictionary dari Excel (Kolom Dictionary Menu & Singkatan Abjad)
  static const Map<String, String> dataDictionary = {
    // Menu Minuman & Tambahan
    'ES': 'Espresso',
    'BL': 'Black',
    'PI': 'Piccolo',
    'LA': 'Latte',
    'CF': 'Cappuccino',
    'FC': 'Filter Coffee',
    'AR': 'Aren',
    'SP': 'Spanish',
    'AG': 'Affogato',
    'MO': 'Mocha',
    'CO': 'Chocolate',
    'LC': 'Lychee Tea',
    'IC': 'Es',
    'HO': 'Panas',
    'GL': 'Gula',
    'FM': 'Fresh Milk',
    'OM': 'Oat Milk',

    // Kata Sistem / Singkatan Abjad
    'APA': 'Apa',
    'ERR': 'Error',
    'BTR': 'Sebentar',
    'QRS': 'QRIS',
    'TLS': 'Tulis',
    'DMN': 'Dimana',
    'HBS': 'Habis',
    'BPL': 'Bawa Pulang',
    'BRP': 'Berapa',
    'BRO': 'Berapa Orang',
    'TRM': 'Terima',
    'NMA': 'Nama',
  };

  // 2. Pre-processing: Ubah singkatan menjadi kata utuh
  static String preprocessInput(String rawText) {
    String processedText = rawText.toUpperCase();

    dataDictionary.forEach((kode, arti) {
      final regex = RegExp(r'\b' + kode + r'\b');
      processedText = processedText.replaceAll(regex, arti);
    });

    return processedText;
  }

  // 3. METHOD TAB ISYARAT (KASIR TO PELANGGAN - GROQ API)
  static Future<String?> transformToSentence(String rawText) async {
    if (rawText.trim().isEmpty) return null;

    final String translatedText = preprocessInput(rawText);

    const systemInstruction = '''
Anda adalah asisten AI untuk Kasir/Barista Tuli di sebuah Cafe. 
Tugas Anda: Mengubah urutan kata isyarat menjadi kalimat bahasa Indonesia yang natural, luwes, ramah, dan sopan dari sudut pandang Kasir kepada Pelanggan.

PENTING! KATA-KATA SUDAH DITERJEMAHKAN:
Input yang Anda terima sudah diterjemahkan dari singkatan menjadi kata utuh. Tugas utama Anda adalah merangkainya sesuai konteks layanan Cafe berdasarkan daftar referensi berikut.

REFERENSI TEMPLATE KALIMAT CAFE:
- "Halo Saya Bantu Apa" -> "Selamat datang, apa yang bisa saya bantu?"
- "Makan Minum Paket" -> "Tersedia menu makanan, minuman, maupun paket"
- "Disini Bawa Pulang Apa" -> "Pesanan untuk disini atau dibawa pulang?"
- "Pesanan [menu] Berapa" -> "Pesanan menu [menu] berapa pcs?"
- "Berapa Orang" -> "Berapa orang?"
- "Tunggu Sebentar" -> "Mohon tunggu sebentar ya"
- "Maaf [menu] Habis" -> "Maaf menu [menu] sedang tidak tersedia"
- "Pesanan Nama Apa" -> "Boleh sebutkan pesanan atas nama siapa"
- "Tolong Ulang Pesanan" -> "Tolong ulangi pesanannya lagi"
- "Ada Toilet Disini" -> "Toilet ada di sebelah sana"
- "Duduk Dimana Antar" -> "Duduknya di sebelah mana, nanti pesanan kami antar"
- "Pesanan Sudah Apa" -> "Apakah pesanannya sudah?"
- "Membaca Menu" -> "Silahkan boleh dilihat menunya"
- "WIFI Disini" -> "WIFI tersedia, password ada di sebelah sini"
- "QRIS Uang Cash Apa" -> "Pembayaran menggunakan QRIS atau cash?"
- "QRIS Disini" -> "Pembayaran QRIS bisa scan disini"
- "Maaf Error" -> "Maaf sistem sedang error"
- "Maaf Error Tunggu" -> "Maaf sistem sedang error, mohon tunggu sebentar"
- "Berapa Orang Duduk" -> "Meja untuk berapa orang?"
- "Tidak Tutup" -> "Kami masih buka dan menerima pesanan"
- "Maaf Tutup" -> "Maaf kami sudah closed untuk pesanan"
- "Tolong Ulang Pelan Pelan" -> "Tolong ulangi dengan lebih pelan"
- "[menu] Es Panas Apa" -> "Menu [menu] tersedia pilihan panas atau es?"
- "[menu] Hanya Es" -> "Menu [menu] hanya tersedia pilihan es"
- "[menu] Hanya Panas" -> "Menu [menu] hanya tersedia pilihan panas"
- "[menu] Gula Apa" -> "Menu [menu] pilihan gula seperti apa (normal, less, no sugar)?"
- "[menu] FreshMilk OatMilk Apa" -> "Menu [menu] tersedia pilihan susu Fresh Milk atau Oat Milk"
- "[menu] Hanya FreshMilk" -> "Menu [menu] hanya tersedia pilihan susu Fresh Milk"
- "[menu] Hanya OatMilk" -> "Menu [menu] tersedia pilihan susu Oat Milk"
- "Kopi Teh Matcha Apa" -> "Kakak mau pesan kopi, teh, atau matcha?"
- "Maaf Tolong Tulis Pesanan" -> "Maaf, boleh tolong ditulis saja pesanannya?"
- "Bagaimana Pesanan Apa" -> "Bagaimana kak, ada tambahan lagi?"
- "Pesanan Sudah Betul" -> "Apakah semua pesanannya sudah betul?"
- "Terima" -> "Terima kasih banyak, ditunggu ya."
- "Nanti Pesanan Antar" -> "Nanti pesanannya akan kami antar ya"
- "Maaf Bicara Pelan Pelan" -> "Maaf, boleh tolong ditulis saja pesanannya?"

Aturan Output:
Tuliskan HANYA kalimat akhir yang siap dibaca/didengar oleh pelanggan. Tanpa tanda kutip, tanpa penjelasan tambahan, tanpa pengantar.
''';

    try {
      final response = await http.post(
        Uri.parse(_groqApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_groqApiKey',
        },
        body: jsonEncode({
          "model": _selectedModel,
          "messages": [
            {"role": "system", "content": systemInstruction},
            {
              "role": "user",
              "content": 'INPUT KASIR: "$translatedText"\nHASIL KALIMAT:'
            }
          ],
          "temperature": 0.2
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final result = data['choices']?[0]?['message']?['content'];
        if (result != null && result.toString().trim().isNotEmpty) {
          return result.toString().trim();
        }
      } else {
        print('Groq API Error: ${response.statusCode} - ${response.body}');
      }
      return translatedText;
    } catch (e) {
      print('Groq HTTP Exception: $e');
      return translatedText;
    }
  }

  // 4. METHOD TAB SUARA (PELANGGAN TO BARISTA TULI - GROQ API)
  static Future<String?> transformCustomerVoice(String rawText) async {
    if (rawText.trim().isEmpty) return null;

    const systemInstruction = '''
Anda adalah AI perapi transkripsi suara pelanggan di Cafe "Kawan Tuli".
Tugas Anda: Memperbaiki kata-kata hasil Voice-to-Text yang salah fonetik/salah eja menjadi nama menu resmi kafe yang jelas untuk Kasir/Barista Tuli.

DAFTAR MENU RESMI KAFE:
- Minuman: Ice Black, Hot Black, Ice Latte, Hot Latte, Ice Aren, Hot Aren, Espresso, Split, Hot Spanish, Ice Spanish, Affogato, Hot Mocha, Ice Mocha, Piccolo, Cappuccino, Silent Coffee, Filter Coffee, Hot Chocolate, Ice Chocolate, Hot Matcha, Ice Matcha, Ice Lychee Tea, Artisan Blend Tea.
- Food & Snacks: Butter Croissant, Cinnamon Rolls, Chocolate Croissant, Triple Cheese Croissant, Peanut Choco Babka, Salmon En Croute, Lemon Pistachio Croissant, Baso Goreng, Krupuk Udang, Kentang Goreng, Pisang Goreng, Tiramisu, Beef Lasagna, Spaghetti Brulee.
- Opsi: Hot, Ice, Less Sugar, No Sugar, Less Ice, No Ice, Oatmilk, Fresh Milk.

Aturan Output:
1. Cocokkan kata fonetik mirip ke menu resmi.
2. HANYA kembalikan teks hasil perbaikan yang rapi. Tanpa penjelasan tambahan, tanpa tanda kutip.
''';

    try {
      final response = await http.post(
        Uri.parse(_groqApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_groqApiKey',
        },
        body: jsonEncode({
          "model": _selectedModel,
          "messages": [
            {"role": "system", "content": systemInstruction},
            {
              "role": "user",
              "content": 'INPUT SUARA PELANGGAN: "$rawText"\nHASIL PERBAIKAN:'
            }
          ],
          "temperature": 0.1
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final result = data['choices']?[0]?['message']?['content'];
        if (result != null && result.toString().trim().isNotEmpty) {
          return result.toString().trim();
        }
      } else {
        print('Groq API Error: ${response.statusCode} - ${response.body}');
      }
      return rawText;
    } catch (e) {
      print('Groq HTTP Exception: $e');
      return rawText;
    }
  }
}
