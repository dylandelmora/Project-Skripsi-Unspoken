import 'dart:convert';
import 'dart:io';

class GeminiService {
  // Masukkan API Key Groq Anda di sini
  static const String _apiKey =
      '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';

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

  // 2. Fungsi untuk mengubah singkatan menjadi kata utuh
  static String preprocessInput(String rawText) {
    String processedText = rawText.toUpperCase();

    dataDictionary.forEach((kode, arti) {
      // Regex \b memastikan hanya kata yang berdiri sendiri yang diganti.
      final regex = RegExp(r'\b' + kode + r'\b');
      processedText = processedText.replaceAll(regex, arti);
    });

    return processedText;
  }

  static Future<String?> transformToSentence(String rawText) async {
    if (rawText.trim().isEmpty) return null;

    // Jalankan pre-processing: ubah singkatan menjadi kata utuh
    final String translatedText = preprocessInput(rawText);

    // Prompt sistem difokuskan pada perangkaian template kalimat dari Excel
    final systemInstruction = '''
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

    final userMessage = 'INPUT KASIR: "$translatedText"\nHASIL KALIMAT:';

    try {
      final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
      final request = await HttpClient().postUrl(url);

      request.headers.set('Authorization', 'Bearer $_apiKey');
      request.headers.contentType = ContentType.json;

      final body = jsonEncode({
        "model": "llama-3.1-8b-instant",
        "messages": [
          {"role": "system", "content": systemInstruction},
          {"role": "user", "content": userMessage}
        ],
        "temperature": 0.2 // Suhu rendah agar AI patuh pada template
      });

      request.write(body);
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        print('Groq HTTP Error: ${response.statusCode} - $responseBody');
        return 'Maaf, gagal memproses kalimat. Mohon ulangi.';
      }
    } catch (e) {
      print('Groq Exception: $e');
      return 'Maaf, gagal memproses kalimat. Mohon ulangi.';
    }
  }
}
