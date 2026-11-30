
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _accountsKey = 'accounts';
  static const String _currentUserKey = 'current_user';

  // Get all registered accounts.
  static Future<List<Map<String, dynamic>>> _getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_accountsKey);

    if (data == null) return [];

    final decoded = jsonDecode(data) as List;

    return decoded
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Create a new account.
  // Returns null when successful, otherwise an error message.
  static Future<String?> register(
      String email,
      String password,
      ) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _getAccounts();

    final normalizedEmail = email.trim().toLowerCase();

    final exists = accounts.any(
          (account) => account['email'] == normalizedEmail,
    );

    if (exists) {
      return 'This email is already registered.';
    }

    accounts.add({
      'email': normalizedEmail,
      'password': password,
    });

    await prefs.setString(
      _accountsKey,
      jsonEncode(accounts),
    );

    await prefs.setString(_currentUserKey, normalizedEmail);

    return null;
  }

  // Login with an existing account.
  // Returns null when successful, otherwise an error message.
  static Future<String?> login(
      String email,
      String password,
      ) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _getAccounts();

    final normalizedEmail = email.trim().toLowerCase();

    final accountExists = accounts.any(
          (account) =>
      account['email'] == normalizedEmail &&
          account['password'] == password,
    );

    if (!accountExists) {
      return 'Invalid email or password.';
    }

    await prefs.setString(_currentUserKey, normalizedEmail);

    return null;
  }

  // Check whether a user is logged in.
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey) != null;
  }

  // Get the current user's email.
  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  // Logout the current user.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Each user has a separate favorites list.
  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final email = await getCurrentUser();

    if (email == null) return [];

    return prefs.getStringList('favorites_$email') ?? [];
  }

  static Future<void> addFavorite(String animeId) async {
    final prefs = await SharedPreferences.getInstance();
    final email = await getCurrentUser();

    if (email == null) return;

    final key = 'favorites_$email';
    final favorites = prefs.getStringList(key) ?? [];

    if (!favorites.contains(animeId)) {
      favorites.add(animeId);
      await prefs.setStringList(key, favorites);
    }
  }

  static Future<void> removeFavorite(String animeId) async {
    final prefs = await SharedPreferences.getInstance();
    final email = await getCurrentUser();

    if (email == null) return;

    final key = 'favorites_$email';
    final favorites = prefs.getStringList(key) ?? [];

    favorites.remove(animeId);
    await prefs.setStringList(key, favorites);
  }

  static Future<bool> isFavorite(String animeId) async {
    final favorites = await getFavorites();
    return favorites.contains(animeId);
  }
}
