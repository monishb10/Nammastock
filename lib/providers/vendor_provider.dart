import 'package:flutter_riverpod/flutter_riverpod.dart';

class VendorProvider {
  const VendorProvider();
}

final vendorProvider = Provider<VendorProvider>((ref) => const VendorProvider());
