import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDOlc8GoRgMQdwZ-Mvqp5fl9_BtcfUgs0o',
    appId: '1:546877125129:web:079616f8be8ad9e943fed8',
    messagingSenderId: '546877125129',
    projectId: 'khapa-dcdbc',
    authDomain: 'khapa-dcdbc.firebaseapp.com',
    storageBucket: 'khapa-dcdbc.firebasestorage.app',
    measurementId: 'G-C6GSBFKTKY',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDOlc8GoRgMQdwZ-Mvqp5fl9_BtcfUgs0o',
    appId: '1:546877125129:android:9a9195874361b11043fed8',
    messagingSenderId: '546877125129',
    projectId: 'khapa-dcdbc',
    storageBucket: 'khapa-dcdbc.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDOlc8GoRgMQdwZ-Mvqp5fl9_BtcfUgs0o',
    appId: '1:546877125129:ios:000000000000000043fed8',
    messagingSenderId: '546877125129',
    projectId: 'khapa-dcdbc',
    storageBucket: 'khapa-dcdbc.firebasestorage.app',
    iosBundleId: 'com.khapa.app',
  );
}