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
  static FirebaseOptions get web {
    return FirebaseOptions(
      apiKey: 'AIzaSyDi6Xg1Q8VrjvxQm9nR2pQrT5sU8vW9xYz',
      appId: '1:337100052108:web:5ce9b8897c0727b7568da9',
      messagingSenderId: '337100052108',
      projectId: 'taxidispatchsystem',
      authDomain: 'taxidispatchsystem.firebaseapp.com',
      storageBucket: 'taxidispatchsystem.appspot.com',
    );
  }

  static FirebaseOptions get android {
    return FirebaseOptions(
      apiKey: 'AIzaSyDi6Xg1Q8VrjvxQm9nR2pQrT5sU8vW9xYz',
      appId: '1:337100052108:android:87b1215b61b695cf568da9',
      messagingSenderId: '337100052108',
      projectId: 'taxidispatchsystem',
      storageBucket: 'taxidispatchsystem.appspot.com',
    );
  }

  static FirebaseOptions get ios {
    return FirebaseOptions(
      apiKey: 'AIzaSyDi6Xg1Q8VrjvxQm9nR2pQrT5sU8vW9xYz',
      appId: '1:337100052108:ios:a7d63940368a203c568da9',
      messagingSenderId: '337100052108',
      projectId: 'taxidispatchsystem',
      storageBucket: 'taxidispatchsystem.appspot.com',
      androidClientId: 'com.lanecab.driver',
      iosClientId: 'com.lanecab.driver.ios',
      iosBundleId: 'com.lanecab.driver',
    );
  }

  static FirebaseOptions get macos {
    return FirebaseOptions(
      apiKey: 'AIzaSyDi6Xg1Q8VrjvxQm9nR2pQrT5sU8vW9xYz',
      appId: '1:337100052108:ios:e1e0b2cad9f6dc12568da9',
      messagingSenderId: '337100052108',
      projectId: 'taxidispatchsystem',
      storageBucket: 'taxidispatchsystem.appspot.com',
      iosClientId: 'com.lanecab.driver.macos',
      iosBundleId: 'com.lanecab.driver.macos',
    );
  }

  static FirebaseOptions get windows {
    throw UnsupportedError(
      'DefaultFirebaseOptions have not been configured for windows - '
      'you can reconfigure this by running the FlutterFire CLI again.',
    );
  }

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
}

