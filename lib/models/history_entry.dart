class HistoryEntry {
  final String id;
  final DateTime date;
  final List<String> sentences;
  final String mode; // 'isyarat' or 'suara'

  HistoryEntry({
    required this.id,
    required this.date,
    required this.sentences,
    required this.mode,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'sentences': sentences,
        'mode': mode,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'],
        date: DateTime.parse(json['date']),
        sentences: List<String>.from(json['sentences']),
        mode: json['mode'],
      );
}
