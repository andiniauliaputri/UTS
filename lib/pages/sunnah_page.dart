import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import '../services/prayer_time_service.dart';

class SunnahPage extends StatefulWidget {
  const SunnahPage({super.key});

  @override
  State<SunnahPage> createState() => _SunnahPageState();
}

class _SunnahPageState extends State<SunnahPage> {
  final PrayerTimeService _prayerTimeService = PrayerTimeService();
  Map<String, String>? _sunnahTimes;
  bool _isLoading = true;

  final List<Map<String, dynamic>> _sunnahInfo = [
    {
      'name': 'Shalat Dhuha',
      'icon': Icons.wb_sunny,
      'color': Colors.orange,
      'rakaat': '2-12 rakaat',
      'description':
          'Shalat Dhuha dilakukan setelah matahari terbit hingga menjelang waktu Dzuhur. Waktu utamanya adalah saat matahari sudah tinggi (panas terik).',
      'virtue':
          'Barangsiapa yang shalat Dhuha 12 rakaat, Allah akan membangunkan untuknya istana dari emas di surga. (HR. Tirmidzi)',
    },
    {
      'name': 'Shalat Tahajud',
      'icon': Icons.nights_stay,
      'color': Colors.indigo,
      'rakaat': '2-8 rakaat',
      'description':
          'Shalat Tahajud dilakukan pada sepertiga malam terakhir, setelah tidur. Waktu paling utama adalah menjelang fajar.',
      'virtue':
          'Allah turun ke langit dunia pada sepertiga malam terakhir dan berfirman: "Siapa yang berdoa kepada-Ku, Aku kabulkan." (HR. Bukhari)',
    },
    {
      'name': 'Shalat Witir',
      'icon': Icons.star,
      'color': Colors.purple,
      'rakaat': '1-11 rakaat (ganjil)',
      'description':
          'Shalat Witir dilakukan setelah shalat Isya hingga menjelang Subuh. Minimal 1 rakaat, dan paling utama 11 rakaat.',
      'virtue':
          'Sesungguhnya Allah itu witir (ganjil) dan menyukai yang witir (ganjil). (HR. Bukhari)',
    },
    {
      'name': 'Shalat Rawatib',
      'icon': Icons.auto_awesome,
      'color': Colors.teal,
      'rakaat': '12 rakaat',
      'description':
          'Shalat sunnah sebelum/sesudah shalat fardhu:\n• 2 rakaat sebelum Subuh\n• 4 sebelum & 2 sesudah Dzuhur\n• 2 sesudah Maghrib\n• 2 sesudah Isya',
      'virtue':
          'Barangsiapa yang menjaga 12 rakaat sunnah rawatib, Allah akan membangunkan rumah untuknya di surga. (HR. Muslim)',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadSunnahTimes();
  }

  Future<void> _loadSunnahTimes() async {
    try {
      final prayerTimes = await _prayerTimeService.getPrayerTimes();
      final sunnahTimes = _prayerTimeService.getSunnahPrayerTimes(prayerTimes);

      setState(() {
        _sunnahTimes = sunnahTimes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading times: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8F1),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'SHALAT SUNNAH',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.purple.shade400,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with quote
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.purple.shade300, Colors.purple.shade500],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.mosque,
                            size: 48,
                            color: Colors.white.withOpacity(0.9),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '"Shalat sunnah bukan sekadar tambahan, tapi bukti cinta kita pada Allah melalui kejujuran."',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: Colors.white,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Quick Time Reference
                    if (_sunnahTimes != null) _buildQuickTimeCard(),

                    const SizedBox(height: 24),

                    // Title
                    const Text(
                      'Panduan Shalat Sunnah',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Sunnah Prayer Cards
                    ..._sunnahInfo.map((prayer) => _buildSunnahCard(prayer)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildQuickTimeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.access_time, color: Colors.purple.shade400),
              const SizedBox(width: 8),
              const Text(
                'Waktu Pelaksanaan Hari Ini',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTimeRow('Dhuha', _sunnahTimes!['Dhuha (Mulai)']!, 
              _sunnahTimes!['Dhuha (Akhir)']!, Colors.orange),
          const Divider(height: 24),
          _buildTimeRow('Tahajud', _sunnahTimes!['Tahajud (Mulai)']!, 
              _sunnahTimes!['Tahajud (Akhir)']!, Colors.indigo),
          const Divider(height: 24),
          _buildTimeRow('Witir', _sunnahTimes!['Witir (Mulai)']!, 
              _sunnahTimes!['Witir (Akhir)']!, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildTimeRow(String name, String startTime, String endTime, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$startTime - $endTime',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSunnahCard(Map<String, dynamic> prayer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (prayer['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              prayer['icon'] as IconData,
              color: prayer['color'] as Color,
              size: 28,
            ),
          ),
          title: Text(
            prayer['name'],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            prayer['rakaat'],
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, 
                            size: 20, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            prayer['description'],
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blue.shade900,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Virtue
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.auto_awesome, 
                            size: 20, color: Colors.green.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Keutamaan:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                prayer['virtue'],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.green.shade800,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}