import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/app_settings_service.dart';
import '../services/auth_local_service.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  bool isLoading = true;

  AppSettingsData settings = AppSettingsData(
    darkMode: false,
    language: 'Indonesia',
    temperatureUnit: 'Celsius',
    autoDetectLocation: true,
    autoRefresh: true,
    dataSaver: false,
    showPopupInfo: true,
  );

  @override
  void initState() {
    super.initState();
    _checkAccessAndLoadSettings();
  }

  Future<void> _checkAccessAndLoadSettings() async {
    final isGuest = await AuthLocalService.isGuestMode();

    if (!mounted) return;

    if (isGuest) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final savedSettings = await AppSettingsService.getSettings();

    if (!mounted) return;

    setState(() {
      settings = savedSettings;
      isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    await AppSettingsService.saveSettings(settings);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan berhasil disimpan'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  Future<void> _chooseLanguage() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _cardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _OptionTile(
                  title: 'Indonesia',
                  isSelected: settings.language == 'Indonesia',
                  onTap: () {
                    Navigator.pop(context, 'Indonesia');
                  },
                ),
                const SizedBox(height: 10),
                _OptionTile(
                  title: 'English',
                  isSelected: settings.language == 'English',
                  onTap: () {
                    Navigator.pop(context, 'English');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        settings = settings.copyWith(language: result);
      });
    }
  }

  Future<void> _chooseTemperatureUnit() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _cardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _OptionTile(
                  title: 'Celsius',
                  isSelected: settings.temperatureUnit == 'Celsius',
                  onTap: () {
                    Navigator.pop(context, 'Celsius');
                  },
                ),
                const SizedBox(height: 10),
                _OptionTile(
                  title: 'Fahrenheit',
                  isSelected: settings.temperatureUnit == 'Fahrenheit',
                  onTap: () {
                    Navigator.pop(context, 'Fahrenheit');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        settings = settings.copyWith(temperatureUnit: result);
      });
    }
  }

  Color _backgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF1F6FF);
  }

  static Color _cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : Colors.white;
  }

  Color _textColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : darkText;
  }

  Color _softTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFCBD5E1)
        : softText;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: _backgroundColor(context),
        body: const Center(
          child: CircularProgressIndicator(
            color: primaryBlue,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _backgroundColor(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Settings',
                        style: TextStyle(
                          color: _textColor(context),
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Atur aplikasi sesuai kebutuhan',
                        style: TextStyle(
                          color: _softTextColor(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCEBFA),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                'Tampilan',
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 14),

              _SettingValueTile(
                title: 'Dark Mode',
                valueText: settings.darkMode ? 'On' : 'Off',
                showSwitch: true,
                switchValue: settings.darkMode,
                onSwitchChanged: (value) {
                  setState(() {
                    settings = settings.copyWith(darkMode: value);
                  });
                },
              ),

              const SizedBox(height: 12),

              _SettingValueTile(
                title: 'Bahasa',
                valueText: settings.language,
                onTap: _chooseLanguage,
              ),

              const SizedBox(height: 12),

              _SettingValueTile(
                title: 'Satuan Suhu',
                valueText: settings.temperatureUnit,
                onTap: _chooseTemperatureUnit,
              ),

              const SizedBox(height: 24),

              Text(
                'Cuaca',
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 14),

              _SettingValueTile(
                title: 'Auto detect lokasi',
                showSwitch: true,
                switchValue: settings.autoDetectLocation,
                onSwitchChanged: (value) {
                  setState(() {
                    settings = settings.copyWith(autoDetectLocation: value);
                  });
                },
              ),

              const SizedBox(height: 12),

              _SettingValueTile(
                title: 'Refresh otomatis',
                showSwitch: true,
                switchValue: settings.autoRefresh,
                onSwitchChanged: settings.dataSaver
                    ? null
                    : (value) {
                        setState(() {
                          settings = settings.copyWith(autoRefresh: value);
                        });
                      },
              ),

              const SizedBox(height: 12),

              _SettingValueTile(
                title: 'Hemat data',
                showSwitch: true,
                switchValue: settings.dataSaver,
                onSwitchChanged: (value) {
                  setState(() {
                    settings = settings.copyWith(
                      dataSaver: value,
                      autoRefresh: value ? false : settings.autoRefresh,
                      showPopupInfo: value ? false : settings.showPopupInfo,
                    );
                  });
                },
              ),

              const SizedBox(height: 42),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingValueTile extends StatelessWidget {
  final String title;
  final String? valueText;
  final VoidCallback? onTap;
  final bool showSwitch;
  final bool switchValue;
  final ValueChanged<bool>? onSwitchChanged;

  const _SettingValueTile({
    required this.title,
    this.valueText,
    this.onTap,
    this.showSwitch = false,
    this.switchValue = false,
    this.onSwitchChanged,
  });

  Color _cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : Colors.white;
  }

  Color _textColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : darkText;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: showSwitch ? null : onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: _cardColor(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF334155)
                : const Color(0xFFDCE8F8),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: _textColor(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (showSwitch)
              Switch(
                value: switchValue,
                activeColor: primaryBlue,
                onChanged: onSwitchChanged,
              )
            else
              Text(
                valueText ?? '',
                style: const TextStyle(
                  color: primaryBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryBlue.withOpacity(0.12)
              : isDark
                  ? const Color(0xFF0F172A)
                  : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryBlue : const Color(0xFFDCE8F8),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : darkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: primaryBlue,
              ),
          ],
        ),
      ),
    );
  }
}