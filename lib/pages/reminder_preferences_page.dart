import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class ReminderPreferencesPage extends StatefulWidget {
  final UserModel user;

  const ReminderPreferencesPage({super.key, required this.user});

  @override
  State<ReminderPreferencesPage> createState() =>
      _ReminderPreferencesPageState();
}

class _ReminderPreferencesPageState extends State<ReminderPreferencesPage> {
  final ApiService _apiService = ApiService();

  bool shubuhReminder = false;
  bool dhuhrReminder = false;
  bool asharReminder = false;
  bool maghribReminder = false;
  bool isyaReminder = false;

  bool dhuhaReminder = false;
  bool tahajudReminder = false;
  bool witirReminder = false;

  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();

    setState(() {
      shubuhReminder = prefs.getBool('shubuhReminder') ?? true;
      dhuhrReminder = prefs.getBool('dhuhrReminder') ?? true;
      asharReminder = prefs.getBool('asharReminder') ?? true;
      maghribReminder = prefs.getBool('maghribReminder') ?? true;
      isyaReminder = prefs.getBool('isyaReminder') ?? true;

      dhuhaReminder = prefs.getBool('dhuhaReminder') ?? false;
      tahajudReminder = prefs.getBool('tahajudReminder') ?? false;
      witirReminder = prefs.getBool('witirReminder') ?? false;

      _isLoading = false;
    });
  }

  Future<void> _savePreferences() async {
    setState(() => _isSaving = true);

    final success = await _apiService.updateReminderPreferences(
      userId: widget.user.id,
      shubuhReminder: shubuhReminder,
      dhuhrReminder: dhuhrReminder,
      asharReminder: asharReminder,
      maghribReminder: maghribReminder,
      isyaReminder: isyaReminder,
      dhuhaReminder: dhuhaReminder,
      tahajudReminder: tahajudReminder,
      witirReminder: witirReminder,
    );

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Preferences saved successfully'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Failed to save preferences'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Reminder Preferences"),
          backgroundColor: Colors.purple.shade400,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reminder Preferences"),
        backgroundColor: Colors.purple.shade400,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Prayer Reminder",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            _buildSwitchTile('Shubuh', shubuhReminder, (value) {
              setState(() => shubuhReminder = value);
            }),
            _buildSwitchTile('Dhuhr', dhuhrReminder, (value) {
              setState(() => dhuhrReminder = value);
            }),
            _buildSwitchTile('Ashar', asharReminder, (value) {
              setState(() => asharReminder = value);
            }),
            _buildSwitchTile('Maghrib', maghribReminder, (value) {
              setState(() => maghribReminder = value);
            }),
            _buildSwitchTile('Isya', isyaReminder, (value) {
              setState(() => isyaReminder = value);
            }),

            const SizedBox(height: 24),

            const Text(
              "Sunnah Reminder",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            _buildSwitchTile('Dhuha', dhuhaReminder, (value) {
              setState(() => dhuhaReminder = value);
            }),
            _buildSwitchTile('Tahajud', tahajudReminder, (value) {
              setState(() => tahajudReminder = value);
            }),
            _buildSwitchTile('Witir', witirReminder, (value) {
              setState(() => witirReminder = value);
            }),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _savePreferences,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade400,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Save",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.purple.shade400,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }
}
