import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kopi_keliling_app/data/dummy_drivers.dart';
import 'package:kopi_keliling_app/models/app_user.dart';
import 'package:kopi_keliling_app/models/driver_account.dart';
import 'package:kopi_keliling_app/services/firebase_service.dart';

class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    List<DriverAccount> Function()? getDriverAccounts,
  }) : _auth = auth,
       _firestore = firestore,
       _getDriverAccounts = getDriverAccounts;

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;
  final List<DriverAccount> Function()? _getDriverAccounts;

  static const demoAccounts = {
    'admin@kopikeliling.id': _DemoAccount(
      password: 'kopi123',
      role: UserRole.admin,
      name: 'Admin Kopi Keliling Indonesia',
      id: 'admin_demo',
    ),
  };

  List<DriverAccount> get _driverAccounts {
    final fromStore = _getDriverAccounts?.call();
    if (fromStore == null || fromStore.isEmpty) {
      return kDefaultDriverAccounts;
    }
    return mergeDriverAccounts(fromStore);
  }

  Future<AppUser?> signIn(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPassword = password.trim();

    final driver = findDriverByEmail(
      normalizedEmail,
      accounts: _driverAccounts,
    );
    if (driver != null && driver.password == trimmedPassword) {
      return driver.asUser;
    }

    final demo = demoAccounts[normalizedEmail];
    if (demo != null && demo.password == trimmedPassword) {
      return AppUser(
        id: demo.id,
        email: normalizedEmail,
        name: demo.name,
        role: demo.role,
      );
    }

    if (!FirebaseService.isReady || _auth == null) {
      return null;
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: trimmedPassword,
      );
      final uid = credential.user?.uid;
      if (uid == null) return null;

      final profile = await _loadUserProfile(uid, normalizedEmail);
      if (profile != null) return profile;

      final authEmail = credential.user?.email ?? normalizedEmail;
      final displayName = credential.user?.displayName ?? 'Pengguna';
      return AppUser(
        id: uid,
        email: authEmail,
        name: displayName,
        role: UserRole.driver,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e));
    } catch (e) {
      debugPrint('Firebase login error: $e');
      return null;
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return 'Login gagal: ${e.message ?? e.code}';
    }
  }

  Future<void> signOut() async {
    if (FirebaseService.isReady && _auth != null) {
      try {
        await _auth.signOut();
      } catch (_) {}
    }
  }

  Future<AppUser?> _loadUserProfile(String uid, String email) async {
    if (_firestore == null) return null;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return AppUser.fromMap(uid, doc.data()!);
      }
      final snap = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        final matchedDoc = snap.docs.first;
        return AppUser.fromMap(matchedDoc.id, matchedDoc.data());
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class _DemoAccount {
  const _DemoAccount({
    required this.password,
    required this.role,
    required this.name,
    required this.id,
  });

  final String password;
  final UserRole role;
  final String name;
  final String id;
}
