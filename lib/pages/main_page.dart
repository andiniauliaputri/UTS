import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'dart:async';
import '../models/user_model.dart';
import '../services/prayer_time_service.dart';
import '../services/notification_service.dart';
import 'sunnah_page.dart';
import 'settings_page.dart';
import 'record_page.dart';
import 'profile_page.dart';

class MainPage extends StatefulWidget {
  final UserModel user;
  
  const MainPage({super.key, required this.user});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final PrayerTimeService _prayerTimeService = PrayerTimeService();
  final NotificationService _notificationService = NotificationService();
  
  PrayerTimes? _prayerTimes;
  Map<String, String>? _formattedTimes;
  Map<String, dynamic>? _nextPrayer;
  bool _isLoading = true;
  String _errorMessage = '';
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _initializePage();
  }

  Future<void> _initializePage() async {
    try {
      // Initialize notification service
      await _notificationService.init();
      
      // Load prayer times
      await _loadPrayerTimes();
      
      // Start countdown timer
      _startCountdownTimer();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPrayerTimes() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      final prayerTimes = await _prayerTimeService.getPrayerTimes();
      final formattedTimes = _prayerTimeService.formatPrayerTimes(prayerTimes);
      final nextPrayer = _prayerTimeService.getNextPrayer(prayerTimes);

      setState(() {
        _prayerTimes = prayerTimes;
        _formattedTimes = formattedTimes;
        _nextPrayer = nextPrayer;
        _isLoading = false;
      });

      // Schedule notifications
      await _scheduleNotifications();
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat jadwal shalat: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _scheduleNotifications() async {
    if (_prayerTimes == null) return;

    try {
      // Get reminder settings from user
      Map<String, bool> reminderSettings = {
        'subuhReminder': widget.user.shubuhReminder,
        'dzuhurReminder': widget.user.dhuhrReminder,
        'asharReminder': widget.user.asharReminder,
        'maghribReminder': widget.user.maghribReminder,
        'isyaReminder': widget.user.isyaReminder,
      };

      await _notificationService.schedulePrayerNotifications(
        _prayerTimes!,
        reminderSettings,
      );
    } catch (e) {
      print('Error scheduling notifications: $e');
    }
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_prayerTimes != null) {
        setState(() {
          _nextPrayer = _prayerTimeService.getNextPrayer(_prayerTimes!);
        });
      }
    });
  }

  String _formatCountdown(Duration duration) {
    int hours = duration.inHours;
    int minutes = duration.inMinutes.remainder(60);
    int seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8F1),
      appBar: AppBar(
        title: const Text(
          'SUJUD TIME',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.purple.shade400,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              // PERBAIKAN: Hapus parameter user jika SettingsPage tidak memerlukan
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? _buildErrorWidget()
              : RefreshIndicator(
                  onRefresh: _loadPrayerTimes,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Greeting Card
                          _buildGreetingCard(),
                          const SizedBox(height: 20),

                          // Next Prayer Countdown
                          _buildNextPrayerCard(),
                          const SizedBox(height: 20),

                          // Today's Prayer Schedule
                          _buildPrayerScheduleSection(),
                          const SizedBox(height: 20),

                          // Quick Actions
                          _buildQuickActions(),
                          const SizedBox(height: 20),

                          // Motivational Quote
                          _buildMotivationalQuote(),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadPrayerTimes,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade400,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade300, Colors.purple.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.shade200,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🌙 Assalamu\'alaikum',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.user.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Semoga hari ini penuh berkah 🤲',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard() {
    if (_nextPrayer == null) return const SizedBox();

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
        children: [
          Text(
            'Shalat Berikutnya',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _nextPrayer!['name'],
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.purple.shade400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _nextPrayer!['formattedTime'],
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _formatCountdown(_nextPrayer!['timeLeft']),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.purple.shade700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerScheduleSection() {
    if (_formattedTimes == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jadwal Shalat Hari Ini',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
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
            children: _formattedTimes!.entries.map((entry) {
              // Skip sunrise
              if (entry.key == 'Terbit') return const SizedBox();
              
              bool isNext = _nextPrayer?['name'] == entry.key;
              
              return Container(
                decoration: BoxDecoration(
                  color: isNext ? Colors.purple.shade50 : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isNext ? Colors.purple.shade400 : Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.access_time,
                      color: isNext ? Colors.white : Colors.purple.shade400,
                    ),
                  ),
                  title: Text(
                    entry.key,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isNext ? Colors.purple.shade700 : Colors.black87,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Akses Cepat',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.star,
                title: 'Shalat Sunnah',
                color: Colors.orange.shade400,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SunnahPage()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                icon: Icons.book,
                title: 'Catatan Ibadah',
                color: Colors.green.shade400,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RecordPage()),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotivationalQuote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.format_quote, size: 32, color: Colors.purple.shade300),
          const SizedBox(height: 8),
          const Text(
            'Waktu sujud terbaik adalah saat hati kita khusyuk menghadap Allah. Jadikan setiap shalat sebagai perjalanan spiritual mendekatkan diri kepada-Nya.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}