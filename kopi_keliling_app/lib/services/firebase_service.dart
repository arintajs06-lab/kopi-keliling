import 'package:firebase_core/firebase_core.dart';
import 'package:kopi_keliling_app/firebase_options.dart';

class FirebaseService {
  static bool _ready = false;
  static bool get isReady => _ready;

  static Future<bool> initialize() async {
    if (_ready) return true;
    if (!DefaultFirebaseOptions.isConfigured) {
      return false;
    }
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _ready = true;
      return true;
    } catch (_) {
      return false;
    }
  }
}
