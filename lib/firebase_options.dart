// File generated style placeholder for FlutterFire.
// Gerçek değerler için: dart pub global activate flutterfire_cli && flutterfire configure
//
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web desteklenmiyor.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Bu platform için Firebase options tanımlı değil.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAH-jRft4IaN06ZR1ck8812FnukvC9nV-A',
    appId: '1:809267190343:android:0e434b779d6680f04c2f62',
    messagingSenderId: '809267190343',
    projectId: 'falci-baba-225ad',
    storageBucket: 'falci-baba-225ad.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC6pnoVGCwyP4nXyuAOOyV-XN7Rlzwbhb8',
    appId: '1:809267190343:ios:43ed9a5798e2052f4c2f62',
    messagingSenderId: '809267190343',
    projectId: 'falci-baba-225ad',
    storageBucket: 'falci-baba-225ad.firebasestorage.app',
    iosBundleId: 'com.falcibaba.falciBaba',
  );
}
