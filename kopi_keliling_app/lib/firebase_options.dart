// Jalankan: dart pub global activate flutterfire_cli && flutterfire configure
// Ganti nilai di bawah setelah membuat proyek Firebase "kopi-keliling-db".

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static const String projectId = 'racik-rute';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.windows:
        return windows;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDsV-Ef26nccF_Msu4EIZFSIuWf57ILx5M',
    appId: '1:159778618430:web:e05180d15b34208582256f',
    messagingSenderId: '159778618430',
    projectId: 'racik-rute',
    authDomain: 'racik-rute.firebaseapp.com',
    storageBucket: 'racik-rute.firebasestorage.app',
    measurementId: 'G-1L4XDQTXB4',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD2rQSP7pErLtg3_pJy96hxrKqw985r1yc',
    appId: '1:159778618430:android:4d9b03c083132e2782256f',
    messagingSenderId: '159778618430',
    projectId: 'racik-rute',
    storageBucket: 'racik-rute.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'GANTI_API_KEY_IOS',
    appId: 'GANTI_APP_ID_IOS',
    messagingSenderId: 'GANTI_SENDER_ID',
    projectId: projectId,
    storageBucket: '$projectId.appspot.com',
    iosBundleId: 'com.example.kopiKelilingApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'GANTI_API_KEY_WEB',
    appId: 'GANTI_APP_ID_WEB',
    messagingSenderId: 'GANTI_SENDER_ID',
    projectId: projectId,
    authDomain: '$projectId.firebaseapp.com',
    storageBucket: '$projectId.appspot.com',
  );

  static bool get isConfigured {
    final options = currentPlatform;
    return options.apiKey.isNotEmpty && !options.apiKey.startsWith('GANTI_');
  }
}