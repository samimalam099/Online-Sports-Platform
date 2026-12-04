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
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAf9gRfI7szx4zi4cyB1bvKuG1qSPqj3Mo',
    appId: '1:458117110733:android:577c634baaf67c0c33c284',
    messagingSenderId: '458117110733',
    projectId: 'play-ccbd7',
    storageBucket: 'play-ccbd7.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAf9gRfI7szx4zi4cyB1bvKuG1qSPqj3Mo',
    appId: '1:458117110733:android:9ca348831c79254233c284',
    messagingSenderId: '458117110733',
    projectId: 'play-ccbd7',
    storageBucket: 'play-ccbd7.firebasestorage.app',
  );
}
