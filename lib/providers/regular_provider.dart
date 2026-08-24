import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegularProvider {
  const RegularProvider();
}

final regularProvider = Provider<RegularProvider>((ref) => const RegularProvider());
