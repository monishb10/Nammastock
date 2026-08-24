import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

abstract final class AppTextStyles {
  static TextTheme get textTheme => GoogleFonts.notoSansTextTheme().apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      );
}
