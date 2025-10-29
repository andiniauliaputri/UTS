import 'package:flutter/material.dart';
import '../services/prayer_record_service.dart';
import '../models/prayer_record_model.dart';

class RecordPage extends StatefulWidget {
  const RecordPage({super.key});

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  late Future<List<PrayerRecord>> _records;

  @override
  void initState() {
    super.initState();
    _records = PrayerRecordService.instance.getAllPrayerRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prayer Records')),
      body: FutureBuilder<List<PrayerRecord>>(
        future: _records,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final records = snapshot.data ?? [];
          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return ListTile(
                title: Text('Date: ${record.date}'),
                subtitle: Text('Prayer: ${record.prayer}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    PrayerRecordService.instance.deletePrayerRecord(record.id!);
                    setState(() {
                      _records = PrayerRecordService.instance.getAllPrayerRecords();
                    });
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
