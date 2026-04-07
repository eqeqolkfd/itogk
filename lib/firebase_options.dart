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
        return windows;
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
    apiKey: 'AIzaSyBXzu5Yt4EMYglLCB1YjnwhceNvD2tYT54',
    appId: '1:1071750548128:web:041b31934821e016f557c5',
    messagingSenderId: '1071750548128',
    projectId: 'prct9-4ebf5',
    authDomain: 'prct9-4ebf5.firebaseapp.com',
    storageBucket: 'prct9-4ebf5.firebasestorage.app',
    measurementId: 'G-9P6TZ8XGD4',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBglk_MW5hLXWIYzn6acB3koHfu-hegVeo',
    appId: '1:1071750548128:android:afea5953e6f46288f557c5',
    messagingSenderId: '1071750548128',
    projectId: 'prct9-4ebf5',
    storageBucket: 'prct9-4ebf5.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAn606q1N84fYxz82jzMMQv3-mnqPN9nJY',
    appId: '1:1071750548128:ios:70bf33f70e8e74a7f557c5',
    messagingSenderId: '1071750548128',
    projectId: 'prct9-4ebf5',
    storageBucket: 'prct9-4ebf5.firebasestorage.app',
    iosBundleId: 'com.example.prct9k',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAn606q1N84fYxz82jzMMQv3-mnqPN9nJY',
    appId: '1:1071750548128:ios:70bf33f70e8e74a7f557c5',
    messagingSenderId: '1071750548128',
    projectId: 'prct9-4ebf5',
    storageBucket: 'prct9-4ebf5.firebasestorage.app',
    iosBundleId: 'com.example.prct9k',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBXzu5Yt4EMYglLCB1YjnwhceNvD2tYT54',
    appId: '1:1071750548128:web:9ee8f1d79bcb7509f557c5',
    messagingSenderId: '1071750548128',
    projectId: 'prct9-4ebf5',
    authDomain: 'prct9-4ebf5.firebaseapp.com',
    storageBucket: 'prct9-4ebf5.firebasestorage.app',
    measurementId: 'G-NJKMEPM189',
  );
}
