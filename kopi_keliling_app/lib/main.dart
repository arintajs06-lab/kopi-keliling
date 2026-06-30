import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/models/app_user.dart';
import 'package:kopi_keliling_app/screens/landing_screen.dart';
import 'package:kopi_keliling_app/screens/login_screen.dart';
import 'package:kopi_keliling_app/screens/driver_pin_screen.dart';
import 'package:kopi_keliling_app/screens/main_navigation.dart';
import 'package:kopi_keliling_app/services/auth_repository.dart';
import 'package:kopi_keliling_app/services/driver_pin_lock.dart';
import 'package:kopi_keliling_app/services/firebase_service.dart';
import 'package:kopi_keliling_app/services/firestore_repository.dart';
import 'package:kopi_keliling_app/store/app_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  runApp(const KopiKelilingApp());
}

class KopiKelilingApp extends StatelessWidget {
  const KopiKelilingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kSystemName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF8F2),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4E342E),
          primary: const Color(0xFF4E342E),
          secondary: const Color(0xFF2E7D32),
        ),
        useMaterial3: true,
      ),
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _hasSeenLanding = false;
  AppUser? _user;
  bool _pinVerified = false;
  late final AppStore _store;
  late final AuthRepository _auth;
  final _pinLocks = DriverPinLockRegistry();

  @override
  void initState() {
    super.initState();
    final firestore = FirebaseService.isReady
        ? FirebaseFirestore.instance
        : null;
    final auth = FirebaseService.isReady ? FirebaseAuth.instance : null;
    _store = AppStore(repository: FirestoreRepository(firestore: firestore));
    _auth = AuthRepository(
      auth: auth,
      firestore: firestore,
      getDriverAccounts: () => _store.driverAccounts,
    );
    _store.initialize();
  }

  Future<void> _onLogout() async {
    await _auth.signOut();
    await _store.clearUser();
    _pinLocks.clearAll();
    setState(() {
      _user = null;
      _pinVerified = false;
    });
  }

  Future<void> _onLoginSuccess(AppUser user) async {
    if (user.isAdmin) {
      await _store.setUser(user);
      if (!mounted) return;
      setState(() {
        _user = user;
        _pinVerified = true;
      });
      return;
    }
    setState(() {
      _user = user;
      _pinVerified = false;
    });
  }

  Future<void> _onPinVerified() async {
    final user = _user;
    if (user == null) return;
    await _store.setUser(user);
    if (!mounted) return;
    setState(() => _pinVerified = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasSeenLanding) {
      return LandingScreen(
        onStart: () => setState(() => _hasSeenLanding = true),
      );
    }
    if (_user == null) {
      return LoginScreen(
        store: _store,
        authRepository: _auth,
        onLoginSuccess: _onLoginSuccess,
      );
    }
    if (_user!.isDriver && !_pinVerified) {
      return DriverPinScreen(
        store: _store,
        user: _user!,
        pinLocks: _pinLocks,
        onVerified: _onPinVerified,
        onCancel: _onLogout,
      );
    }
    return MainNavigationPage(store: _store, onLogout: _onLogout);
  }
}
