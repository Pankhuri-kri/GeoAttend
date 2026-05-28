import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {

    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "YOUR_API_KEY",
    appId: "1:1234567890:android:abcdef",
    messagingSenderId: "1234567890",
    projectId: "geopunch-47b74",
    storageBucket: "geopunch-47b74.appspot.com",
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "YOUR_API_KEY",
    appId: "1:1234567890:web:abcdef",
    messagingSenderId: "1234567890",
    projectId: "geopunch-47b74",
    authDomain: "geopunch-47b74.firebaseapp.com",
    storageBucket: "geopunch-47b74.appspot.com",
  );
}