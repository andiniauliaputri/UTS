class PrayerRecord {
  final int? id;
  final String date;
  final String prayer;
  final String note;

  PrayerRecord({this.id, required this.date, required this.prayer, required this.note});

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'prayer': prayer,
        'note': note,
      };

  factory PrayerRecord.fromMap(Map<String, dynamic> map) => PrayerRecord(
        id: map['id'],
        date: map['date'],
        prayer: map['prayer'],
        note: map['note'],
      );
}
