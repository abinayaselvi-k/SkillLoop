import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

/// Central Firebase initialization manager.
/// Safely initializes Firebase using the generated DefaultFirebaseOptions.
class FirebaseService {
  static bool _isInitialized = false;
  static String? _initializationError;

  static bool get isInitialized => _isInitialized;
  static String? get initializationError => _initializationError;

  static Future<void> initialize() async {
    _initializationError = null;
    try {
      if (Firebase.apps.isNotEmpty) {
        _isInitialized = true;
        return;
      }

      if (kIsWeb) {
        const options = FirebaseOptions(
          apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
          appId: String.fromEnvironment('FIREBASE_APP_ID'),
          messagingSenderId: String.fromEnvironment(
            'FIREBASE_MESSAGING_SENDER_ID',
          ),
          projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
          authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
          storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
        );
        if (options.apiKey.isEmpty ||
            !options.appId.contains(':web:') ||
            options.projectId.isEmpty ||
            options.messagingSenderId.isEmpty ||
            options.authDomain!.isEmpty ||
            options.storageBucket!.isEmpty) {
          throw StateError('Missing or invalid Firebase web settings.');
        }
        await Firebase.initializeApp(options: options);
      } else {
        try {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        } catch (_) {
          // Fallback if running on desktop or without currentPlatform options
          await Firebase.initializeApp();
        }
      }

      _isInitialized = true;
      debugPrint(
        '[FirebaseService] Successfully initialized Firebase with real options',
      );
    } catch (e) {
      _isInitialized = false;
      _initializationError = e.toString();
      debugPrint('[FirebaseService] Firebase init fallback: $e');
    }
  }
}
