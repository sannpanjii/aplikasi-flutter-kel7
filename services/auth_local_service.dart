import 'package:shared_preferences/shared_preferences.dart';

class AuthLocalService {
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _passwordKey = 'user_password';
  static const String _guestKey = 'is_guest';

  // REGISTER
  static Future<void> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_nameKey, name);
    await prefs.setString(_emailKey, email);
    await prefs.setString(_passwordKey, password);

    // Setelah daftar, user bukan guest
    await prefs.setBool(_guestKey, false);
  }

  // LOGIN
  static Future<bool> loginUser({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString(_emailKey);
    final savedPassword = prefs.getString(_passwordKey);

    final bool isSuccess = savedEmail == email && savedPassword == password;

    if (isSuccess) {
      // Kalau login berhasil, mode guest dimatikan
      await prefs.setBool(_guestKey, false);
    }

    return isSuccess;
  }

  // LANJUT TANPA LOGIN
  static Future<void> startGuestSession() async {
    final prefs = await SharedPreferences.getInstance();

    // Aktifkan mode guest
    await prefs.setBool(_guestKey, true);
  }

  // CEK APAKAH USER GUEST
  static Future<bool> isGuestMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_guestKey) ?? false;
  }

  // CEK APAKAH AKUN SUDAH ADA
  static Future<bool> hasAccount() async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString(_emailKey);
    final savedPassword = prefs.getString(_passwordKey);

    return savedEmail != null && savedPassword != null;
  }

  // AMBIL NAMA USER
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_nameKey) ?? 'Pengguna';
  }

  // AMBIL EMAIL USER
  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_emailKey) ?? '';
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_guestKey, true);
  }

  // HAPUS AKUN LOKAL
  static Future<void> clearAccount() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_passwordKey);
    await prefs.setBool(_guestKey, true);
  }
}