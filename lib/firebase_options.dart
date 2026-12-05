import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_dotenv/flutter_dotenv.dart';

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
      default:
        return android;
    }
  }

  static String _env(String key, String fallback) {
    const fromDefine = String.fromEnvironment('');
    if (fromDefine.isNotEmpty) return fromDefine;
    try {
      if (dotenv.isInitialized) {
        final val = dotenv.env[key];
        if (val != null && val.isNotEmpty) return val;
      }
    } catch (_) {}
    return fallback;
  }

  static FirebaseOptions get android => FirebaseOptions(
        apiKey: _env('FIREBASE_API_KEY', ''),
        appId: _env('FIREBASE_APP_ID', ''),
        messagingSenderId: _env('FIREBASE_MESSAGING_SENDER_ID', ''),
        projectId: _env('FIREBASE_PROJECT_ID', ''),
        storageBucket: _env('FIREBASE_STORAGE_BUCKET', ''),
      );

  static FirebaseOptions get web => FirebaseOptions(
        apiKey: _env('FIREBASE_API_KEY', ''),
        appId: _env('FIREBASE_WEB_APP_ID', ''),
        messagingSenderId: _env('FIREBASE_MESSAGING_SENDER_ID', ''),
        projectId: _env('FIREBASE_PROJECT_ID', ''),
        storageBucket: _env('FIREBASE_STORAGE_BUCKET', ''),
      );
}
