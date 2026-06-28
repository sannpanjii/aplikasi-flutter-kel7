import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/auth_local_service.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  bool isCheckingGuest = true;
  String userName = 'User SkyCast';
  String userEmail = 'user@skycast.app';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final isGuest = await AuthLocalService.isGuestMode();

    if (!mounted) return;

    if (isGuest) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final name = await AuthLocalService.getUserName();
    final email = await AuthLocalService.getUserEmail();

    if (!mounted) return;

    setState(() {
      userName = name.isEmpty ? 'User SkyCast' : name;
      userEmail = email.isEmpty ? 'user@skycast.app' : email;
      isCheckingGuest = false;
    });
  }

  Future<void> _logout() async {
    await AuthLocalService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  String _getInitial() {
    if (userName.isEmpty) {
      return 'U';
    }

    return userName.substring(0, 1).toUpperCase();
  }

  Color _backgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF1F6FF);
  }

  Color _cardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : Colors.white;
  }

  Color _borderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF334155)
        : const Color(0xFFDCE8F8);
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
    if (isCheckingGuest) {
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
                        'Profil',
                        style: TextStyle(
                          color: _textColor(context),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kelola akun dan preferensi',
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

              const SizedBox(height: 30),

              // AVATAR DAN IDENTITAS USER
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFDCEBFA),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          _getInitial(),
                          style: const TextStyle(
                            color: primaryBlue,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      userName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textColor(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      userEmail,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _softTextColor(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // MENU PROFIL
              _ProfileMenuTile(
                title: 'Kota Favorit',
                onTap: () {
                  Navigator.pushNamed(context, '/favorite-city');
                },
              ),

              const SizedBox(height: 12),

              _ProfileMenuTile(
                title: 'Riwayat Pencarian',
                onTap: () {
                  Navigator.pushNamed(context, '/search-history');
                },
              ),

              const SizedBox(height: 12),

              _ProfileMenuTile(
                title: 'Peringatan Cuaca',
                onTap: () {
                  Navigator.pushNamed(context, '/weather-alert');
                },
              ),

              const SizedBox(height: 12),

              _ProfileMenuTile(
                title: 'Pengaturan',
                onTap: () {
                  Navigator.pushNamed(context, '/app-settings');
                },
              ),

              const SizedBox(height: 12),

              _ProfileMenuTile(
                title: 'Tentang Aplikasi',
                onTap: () {
                  Navigator.pushNamed(context, '/about');
                },
              ),

              const SizedBox(height: 12),

              _ProfileMenuTile(
                title: 'Keluar Akun',
                isDanger: true,
                onTap: _logout,
              ),

              const SizedBox(height: 54),

              // BOTTOM NAVIGATION
              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: _cardColor(context),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _borderColor(context),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.07),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _BottomNavItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.search,
                      label: 'Search',
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/search');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.grid_view_rounded,
                      label: 'Forecast',
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/forecast');
                      },
                    ),
                    _BottomNavItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      isActive: true,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final String title;
  final bool isDanger;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.title,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFDCE8F8);

    final Color textColor = isDanger
        ? const Color(0xFFDC2626)
        : isDark
            ? Colors.white
            : darkText;

    final Color iconColor = isDanger
        ? const Color(0xFFDC2626)
        : isDark
            ? const Color(0xFFCBD5E1)
            : softText;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 48,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: iconColor,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor = primaryBlue;
    final Color inactiveColor =
        Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFFCBD5E1)
            : softText;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? activeColor : inactiveColor,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? activeColor : inactiveColor,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}