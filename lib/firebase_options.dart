// File generated manually from Firebase project "golf-club-advisors" SDK configs.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDlz_40RGfqHj4B31XSESbG45Kr4-4QTYM',
    appId: '1:760318072598:web:4730d0728525d4c3cc2237',
    messagingSenderId: '760318072598',
    projectId: 'golf-club-advisors',
    authDomain: 'golf-club-advisors.firebaseapp.com',
    storageBucket: 'golf-club-advisors.firebasestorage.app',
    measurementId: 'G-EXF1WLH92N',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDYH8axK1CaCboeTQcwxPVMUA6sXs9zdqU',
    appId: '1:760318072598:android:4f04777d7ebe357dcc2237',
    messagingSenderId: '760318072598',
    projectId: 'golf-club-advisors',
    storageBucket: 'golf-club-advisors.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCutrntL6FFGyZIZ9fo2S9ldy-tf9IxjEs',
    appId: '1:760318072598:ios:2254d11e0de7c3c0cc2237',
    messagingSenderId: '760318072598',
    projectId: 'golf-club-advisors',
    storageBucket: 'golf-club-advisors.firebasestorage.app',
    iosBundleId: 'com.golfclubadvisor.app',
  );
}
