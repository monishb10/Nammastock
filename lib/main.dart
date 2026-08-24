import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize App Check after Firebase and before the app starts using services.
  try {
    if (!kIsWeb && kDebugMode && Platform.isAndroid) {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidDebugProvider(),
      );
      debugPrint('AppCheck: activated Android debug provider for development build.');

      final debugToken = await FirebaseAppCheck.instance.getToken(true);
      if (debugToken == null || debugToken.isEmpty) {
        debugPrint('AppCheck: debug token acquisition returned no token.');
      } else {
        debugPrint('AppCheck: debug token acquired successfully. length=${debugToken.length}');
      }
    } else {
      debugPrint('AppCheck: not activating debug provider (kIsWeb=$kIsWeb, kDebugMode=$kDebugMode, isAndroid=${!kIsWeb && Platform.isAndroid})');
    }
  } catch (e) {
    debugPrint('AppCheck: initialization or token acquisition failed: $e');
  }

  runApp(const ProviderScope(child: NammaStockApp()));
}
