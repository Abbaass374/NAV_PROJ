
// File generated manually from google-services.json and GoogleService-Info.plist.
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
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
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
    apiKey: 'AIzaSyCcUaDjKaP4g-Z9gL_oomnaiBPF5jQMueM',
    appId: '1:340670240752:android:9489e300e030244d072f35',
    messagingSenderId: '340670240752',
    projectId: 'ejust-campus-nav',
    storageBucket: 'ejust-campus-nav.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyANCto--KxfabsqMhQ_-5DtZOr4jLlz2xQ',
    appId: '1:340670240752:ios:2a1c6bcb405ec02d072f35',
    messagingSenderId: '340670240752',
    projectId: 'ejust-campus-nav',
    storageBucket: 'ejust-campus-nav.firebasestorage.app',
    iosClientId:
        '340670240752-rnuv8gvehaf9s7h975d87kqu667inp78.apps.googleusercontent.com',
    iosBundleId: 'com.campusnav.campusNav',
  );
}