import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class ReminderPreferencesPage extends StatefulWidget {
  const ReminderPreferencesPage({super.key});

  @override
  State<ReminderPreferencesPage> createState() => _ReminderPreferencesPageState();
}

class _ReminderPreferencesPageState extends State<ReminderPreferencesPage> {
  final ApiService _apiService = ApiService();
  
  bool _shubuhReminder = true;
  bool _dhuhrReminder = true;
  bool _asharReminder = true;
  bool _maghribReminder = true;
  bool _isyaReminder = true;
  bool _dhuhaReminder = false;
  bool _tahajudReminder = false;
  bool _witirReminder = false;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _shubuhReminder = prefs.getBool('shubuhReminder') ?? true;
        _dhuhrReminder = prefs.getBool('dhuhrReminder') ?? true;
        _asharReminder = prefs.getBool('asharReminder') ?? true;
        _maghribReminder = prefs.getBool('maghribReminder') ?? true;
        _isyaReminder = prefs.getBool('isyaReminder') ?? true;
        _dhuhaReminder = prefs.getBool('dhuhaReminder') ?? false;
        _tahajudReminder = prefs.getBool('tahajudReminder') ?? false;
        _witirReminder = prefs.getBool('witirReminder') ?? false;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading preferences: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePreferences() async {
    setState(() => _isSaving = true);
    try {
      final success = await _apiService.updateReminderPreferences(
        userId: 1,
        shubuhReminder: _shubuhReminder,
        dhuhrReminder: _dhuhrReminder,
        asharReminder: _asharReminder,
        maghribReminder: _maghribReminder,
        isyaReminder: _isyaReminder,
        dhuhaReminder: _dhuhaReminder,
        tahajudReminder: _tahajudReminder,
        witirReminder: _witirReminder,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Reminder preferences saved successfully!'
                  : 'Failed to save preferences',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prayer Reminders'),
        backgroundColor: Colors.purple.shade300,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Enable notifications for prayer times',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Fardh Prayers Section
                      const Text(
                        'Obligatory Prayers',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      _buildReminderSwitch(
                        title: 'Fajr (Shubuh)',
                        subtitle: 'Dawn prayer reminder',
                        icon: Icons.wb_twilight,
                        value: _shubuhReminder,
                        onChanged: (value) {
                          setState(() => _shubuhReminder = value);
                        },
                      ),
                      
                      _buildReminderSwitch(
                        title: 'Dhuhr',
                        subtitle: 'Midday prayer reminder',
                        icon: Icons.wb_sunny,
                        value: _dhuhrReminder,
                        onChanged: (value) {
                          setState(() => _dhuhrReminder = value);
                        },
                      ),
                      
                      _buildReminderSwitch(
                        title: 'Asr',
                        subtitle: 'Afternoon prayer reminder',
                        icon: Icons.wb_cloudy,
                        value: _asharReminder,
                        onChanged: (value) {
                          setState(() => _asharReminder = value);
                        },
                      ),
                      
                      _buildReminderSwitch(
                        title: 'Maghrib',
                        subtitle: 'Sunset prayer reminder',
                        icon: Icons.nights_stay,
                        value: _maghribReminder,
                        onChanged: (value) {
                          setState(() => _maghribReminder = value);
                        },
                      ),
                      
                      _buildReminderSwitch(
                        title: 'Isha',
                        subtitle: 'Night prayer reminder',
                        icon: Icons.nightlight_round,
                        value: _isyaReminder,
                        onChanged: (value) {
                          setState(() => _isyaReminder = value);
                        },
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Sunnah Prayers Section
                      const Text(
                        'Voluntary Prayers',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      _buildReminderSwitch(
                        title: 'Dhuha',
                        subtitle: 'Morning prayer reminder',
                        icon: Icons.light_mode,
                        value: _dhuhaReminder,
                        onChanged: (value) {
                          setState(() => _dhuhaReminder = value);
                        },
                      ),
                      
                      _buildReminderSwitch(
                        title: 'Tahajud',
                        subtitle: 'Late night prayer reminder',
                        icon: Icons.bedtime,
                        value: _tahajudReminder,
                        onChanged: (value) {
                          setState(() => _tahajudReminder = value);
                        },
                      ),
                      
                      _buildReminderSwitch(
                        title: 'Witir',
                        subtitle: 'After Isha prayer reminder',
                        icon: Icons.dark_mode,
                        value: _witirReminder,
                        onChanged: (value) {
                          setState(() => _witirReminder = value);
                        },
                      ),
                    ],
                  ),
                ),
                
                // Save Button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _savePreferences,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade400,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save Preferences',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildReminderSwitch({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        secondary: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.purple.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: Colors.purple.shade700,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.purple.shade400,
      ),
    );
  }
}