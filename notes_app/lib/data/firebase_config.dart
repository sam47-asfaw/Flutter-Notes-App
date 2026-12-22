import 'package:firebase_core/firebase_core.dart';

/// Firebase settings, passed at build time with
/// `--dart-define-from-file=firebase.json`. See `firebase.example.json`.
const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _appId = String.fromEnvironment('FIREBASE_APP_ID');
const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

/// Null when the app was built without Firebase settings.
const FirebaseOptions? firebaseOptions =
    _apiKey == '' || _appId == '' || _projectId == ''
    ? null
    : FirebaseOptions(
        apiKey: _apiKey,
        appId: _appId,
        projectId: _projectId,
        messagingSenderId: _senderId,
        authDomain: _authDomain == '' ? null : _authDomain,
      );
