import 'package:flutter/material.dart';

/// Reusable NS logo widget that loads the asset at `lib/images/ns_logo.png`.
class NsLogo extends StatelessWidget {
  final double size;
  final BoxFit fit;

  const NsLogo({super.key, this.size = 100.0, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'lib/images/ns_logo.png',
      width: size,
      height: size,
      fit: fit,
    );
  }
}
