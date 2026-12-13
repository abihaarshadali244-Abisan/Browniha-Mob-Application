import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One saved account. The password is never stored, only its hash.
class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.phone,
    required this.passwordHash,
    this.provider = 'email',
  });

  final String name;
  final String email;
  final String phone;
  final String passwordHash;
  final String provider;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'email': email,
        'phone': phone,
        'hash': passwordHash,
        'provider': provider,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      passwordHash: (json['hash'] ?? '') as String,
      provider: (json['provider'] ?? 'email') as String,
    );
  }
}

class SignInResult {
  const SignInResult({this.user, this.error, this.notRegistered = false});

  final AppUser? user;
  final String? error;

  /// True when the email has no account yet, so the app can open the register form.
  final bool notRegistered;
}

/// Local account store. Swap the bodies of these methods for your API calls
/// when you add a server.
class AuthStore {
  static const String _usersKey = 'browniha.users.v1';
  static const String _sessionKey = 'browniha.session.v1';

  static String normalize(String email) => email.trim().toLowerCase();

  static String _hash(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  static Future<List<AppUser>> _users() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return <AppUser>[];
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((dynamic e) =>
              AppUser.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return <AppUser>[];
    }
  }

  static Future<void> _saveUsers(List<AppUser> users) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((AppUser u) => u.toJson()).toList()),
    );
  }

  static Future<bool> isRegistered(String email) async {
    final List<AppUser> users = await _users();
    return users.any((AppUser u) => u.email == normalize(email));
  }

  /// Returns null on success, or a message that explains the problem.
  static Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final List<AppUser> users = await _users();
    final String mail = normalize(email);

    if (users.any((AppUser u) => u.email == mail)) {
      return 'This email is already registered. Please sign in.';
    }

    users.add(AppUser(
      name: name.trim(),
      email: mail,
      phone: '+92$phone',
      passwordHash: _hash(password),
    ));
    await _saveUsers(users);
    return null;
  }

  static Future<SignInResult> signIn({
    required String email,
    required String password,
  }) async {
    final List<AppUser> users = await _users();
    final String mail = normalize(email);
    final int index = users.indexWhere((AppUser u) => u.email == mail);

    if (index < 0) return const SignInResult(notRegistered: true);

    final AppUser user = users[index];
    if (user.passwordHash != _hash(password)) {
      return const SignInResult(error: 'Wrong password. Please try again.');
    }
    return SignInResult(user: user);
  }

  /// Demo social sign in. Connect real OAuth later and replace this method.
  static Future<AppUser> signInWithProvider(String provider) async {
    final List<AppUser> users = await _users();
    final String mail =
        'ayesha.khan@${provider.toLowerCase().replaceAll(' ', '')}.demo';
    final int index = users.indexWhere((AppUser u) => u.email == mail);

    if (index >= 0) return users[index];

    final AppUser user = AppUser(
      name: 'Ayesha Khan',
      email: mail,
      phone: '3001234567',
      passwordHash: 'provider',
      provider: provider,
    );
    users.add(user);
    await _saveUsers(users);
    return user;
  }

  static Future<void> setSession(AppUser user) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, user.email);
  }

  static Future<AppUser?> currentUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? email = prefs.getString(_sessionKey);
    if (email == null || email.isEmpty) return null;
    final List<AppUser> users = await _users();
    for (final AppUser u in users) {
      if (u.email == email) return u;
    }
    return null;
  }

  static Future<void> signOut() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
