import 'package:shared_preferences/shared_preferences.dart';


class SessionStorage {

  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'auth_user_id';
  static const _emailKey = 'auth_email';
  static const _firstNameKey = 'auth_first_name';
  static const _lastNameKey = 'auth_last_name';

  SharedPreferences? _prefs;

  String? token;
  int? userId;
  String email = '';
  String firstName = '';
  String lastName = '';

  void Function()? onExpired;

  bool get isLoggedIn => token != null && token!.isNotEmpty;


  Future<void> load() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    token = prefs.getString(_tokenKey);
    userId = prefs.getInt(_userIdKey);
    email = prefs.getString(_emailKey) ?? '';
    firstName = prefs.getString(_firstNameKey) ?? '';
    lastName = prefs.getString(_lastNameKey) ?? '';
  }

  Future<void> save({
    required String token,
    int? userId,
    String email = '',
    String firstName = '',
    String lastName = '',
  }) async {
    this.token = token;
    this.userId = userId;
    this.email = email;
    this.firstName = firstName;
    this.lastName = lastName;

    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (userId != null) await prefs.setInt(_userIdKey, userId);
    await prefs.setString(_emailKey, email);
    await prefs.setString(_firstNameKey, firstName);
    await prefs.setString(_lastNameKey, lastName);
  }

  Future<void> clear() async {
    token = null;
    userId = null;
    email = firstName = lastName = '';

    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_firstNameKey);
    await prefs.remove(_lastNameKey);
  }

  Future<void> expire() async {
    final wasLoggedIn = isLoggedIn;
    await clear();
    if (wasLoggedIn) onExpired?.call();
  }
}