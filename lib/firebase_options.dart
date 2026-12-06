import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _androidAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const String _senderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String _storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  static String _val(String env, String fallback) =>
      env.isNotEmpty ? env : fallback;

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

  static FirebaseOptions get android => FirebaseOptions(
        apiKey: _val(_apiKey, 'AIzaSyAf9gRfI7szx4zi4cyB1bvKuG1qSPqj3Mo'),
        appId: _val(
            _androidAppId, '1:458117110733:android:577c634baaf67c0c33c284'),
        messagingSenderId: _val(_senderId, '458117110733'),
        projectId: _val(_projectId, 'play-ccbd7'),
        storageBucket: _val(_storageBucket, 'play-ccbd7.firebasestorage.app'),
      );

  static FirebaseOptions get web => FirebaseOptions(
        apiKey: _val(_apiKey, 'AIzaSyAf9gRfI7szx4zi4cyB1bvKuG1qSPqj3Mo'),
        appId:
            _val(_webAppId, '1:458117110733:android:9ca348831c79254233c284'),
        messagingSenderId: _val(_senderId, '458117110733'),
        projectId: _val(_projectId, 'play-ccbd7'),
        storageBucket: _val(_storageBucket, 'play-ccbd7.firebasestorage.app'),
      );
}
