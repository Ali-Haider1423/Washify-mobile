// File: lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDcHXOPk7Cjg3EK7l8gi2FEFUytB1MpRYs',
    appId: '1:777716212498:android:1a40fe06a51c5c62f249cb',
    messagingSenderId: '777716212498',
    projectId: 'fir-75f65',
    databaseURL: 'https://fir-75f65-default-rtdb.firebaseio.com',
    storageBucket: 'fir-75f65.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'TODO',
    appId: 'TODO',
    messagingSenderId: 'TODO',
    projectId: 'fir-75f65',
    databaseURL: 'https://fir-75f65-default-rtdb.firebaseio.com',
    storageBucket: 'TODO',
    iosBundleId: 'com.example.washifyMobile',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDinSJ6_qNTcRlLXG504HiadLNWe3VOdf0',
    appId: '1:777716212498:web:f3b778ef53ae856cf249cb',
    messagingSenderId: '777716212498',
    projectId: 'fir-75f65',
    authDomain: 'fir-75f65.firebaseapp.com',
    databaseURL: 'https://fir-75f65-default-rtdb.firebaseio.com',
    storageBucket: 'fir-75f65.firebasestorage.app',
    measurementId: 'G-YVYY5M2BTJ',
  );

}