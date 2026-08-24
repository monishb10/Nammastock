import 'package:flutter_riverpod/flutter_riverpod.dart';

class BillsProvider {
  const BillsProvider();
}

final billsProvider = Provider<BillsProvider>((ref) => const BillsProvider());
