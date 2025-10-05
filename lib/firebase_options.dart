// File generated manually
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Web configuration
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBut7k6YaNIs_M68jUqfQyopAD8PPG7Xg',
    appId: '1:350438042875:web:dc30b77f87c3490687d45e',
    messagingSenderId: '350438042875',
    projectId: 'brokerapp-b3279',
    authDomain: 'brokerapp-b3279.firebaseapp.com',
    storageBucket: '', // empty because you’re using Cloudflare
  );

  // Android configuration
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBBut7k6YaNIs_M68jUqfQyopAD8PPG7Xg',
    appId: '1:350438042875:android:6644c7227c5602a587d45e',
    messagingSenderId: '350438042875',
    projectId: 'brokerapp-b3279',
    storageBucket: '', // empty
  );

  // iOS configuration
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBBut7k6YaNIs_M68jUqfQyopAD8PPG7Xg',
    appId: '1:350438042875:ios:REPLACE_WITH_IOS_APP_ID', // replace if you have iOS app
    messagingSenderId: '350438042875',
    projectId: 'brokerapp-b3279',
    storageBucket: '',
    iosBundleId: 'com.example.brokerapp', // replace with your iOS bundle ID
  );

  // macOS configuration
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBBut7k6YaNIs_M68jUqfQyopAD8PPG7Xg',
    appId: '1:350438042875:ios:REPLACE_WITH_IOS_APP_ID',
    messagingSenderId: '350438042875',
    projectId: 'brokerapp-b3279',
    storageBucket: '',
    iosBundleId: 'com.example.brokerapp',
  );
}
