import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthProvider {
  const AuthProvider();
}

final authProvider = Provider<AuthProvider>((ref) => const AuthProvider());
