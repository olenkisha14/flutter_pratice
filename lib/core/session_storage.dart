import 'package:shared_preferences/shared_preferences.dart';

/// Almacena el token JWT y datos básicos del usuario usando `shared_preferences`
/// para mantener la sesión activa entre reinicios de la app.
///
/// Vive en `core/` porque es compartida entre varias features:
///   - `auth`: persiste (login) y limpia (logout) la sesión.
///   - `cart`, `favorites`, `comments`: leen el token mediante `AuthorizedHttp`.
///
/// Flujo:
///   1. `main.dart` invoca `await load()` antes de `runApp` para leer el disco.
///   2. Una vez cargada, `token` y demás propiedades se consultan en memoria.
class SessionStorage {
  // ⚠️ CAMBIA (opcional): claves en shared_preferences. Si cambias una, las
  // sesiones guardadas con la clave vieja se pierden (no pasa nada).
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

  /// Callback ejecutado cuando el backend responde 401 para redirigir al login.
  void Function()? onExpired;

  bool get isLoggedIn => token != null && token!.isNotEmpty;

  // Recupera los datos de sesión guardados en el dispositivo.
  Future<void> load() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    token = prefs.getString(_tokenKey);
    userId = prefs.getInt(_userIdKey);
    email = prefs.getString(_emailKey) ?? '';
    firstName = prefs.getString(_firstNameKey) ?? '';
    lastName = prefs.getString(_lastNameKey) ?? '';
  }

  // Persiste la sesión tanto en memoria como en disco tras un login exitoso.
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

  // Elimina la sesión actual de memoria y almacenamiento local.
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

  /// Limpia la sesión cuando el token fue rechazado y notifica a la app.
  Future<void> expire() async {
    final wasLoggedIn = isLoggedIn;
    await clear();
    // Evita múltiples redirecciones si varias peticiones fallan con 401 en paralelo.
    if (wasLoggedIn) onExpired?.call();
  }
}
