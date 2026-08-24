import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Firebase options are not configured for web.');
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: 'AIzaSyC0NRHtlsX6wCRSisyD1WDqv9MzrCQNTrw',
          appId: '1:951557351461:android:0c1a58e9ec5615fdcbf7cc',
          messagingSenderId: '951557351461',
          projectId: 'nammastock231',
          storageBucket: 'nammastock231.firebasestorage.app',
        );
      case TargetPlatform.iOS:
        throw UnsupportedError('Firebase options are not configured for iOS.');
      case TargetPlatform.macOS:
        throw UnsupportedError('Firebase options are not configured for macOS.');
      case TargetPlatform.windows:
        throw UnsupportedError('Firebase options are not configured for Windows.');
      case TargetPlatform.linux:
        throw UnsupportedError('Firebase options are not configured for Linux.');
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }
}
