// File generated for Sknk Firebase configuration
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCiMY0wZNkzQzyzhrP7fSwisuDSmNgzYDY',
    appId: '1:131636173239:web:676d1289f3e1a7471df032',
    messagingSenderId: '131636173239',
    projectId: 'sknk-589c0',
    authDomain: 'sknk-589c0.firebaseapp.com',
    storageBucket: 'sknk-589c0.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCiMY0wZNkzQzyzhrP7fSwisuDSmNgzYDY',
    appId: '1:131636173239:android:cdc65af1a78acc4c1df032',
    messagingSenderId: '131636173239',
    projectId: 'sknk-589c0',
    storageBucket: 'sknk-589c0.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCiMY0wZNkzQzyzhrP7fSwisuDSmNgzYDY',
    appId: '1:131636173239:ios:676d1289f3e1a7471df032',
    messagingSenderId: '131636173239',
    projectId: 'sknk-589c0',
    storageBucket: 'sknk-589c0.firebasestorage.app',
    iosBundleId: 'sknk.n',
  );
}

