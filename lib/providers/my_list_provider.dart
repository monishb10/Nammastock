import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyListProvider {
  const MyListProvider();
}

final myListProvider = Provider<MyListProvider>((ref) => const MyListProvider());
