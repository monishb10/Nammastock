import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

class LogoSection extends StatelessWidget {
  const LogoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          'lib/images/last.jpeg',
          width: 140,
          height: 140,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 14),
        Text(
          AppStrings.appName,
          style: GoogleFonts.playfairDisplay(
            color: AppColors.text,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            letterSpacing: .2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          AppStrings.tagline,
          style: GoogleFonts.poppins(
            color: AppColors.mutedText,
            fontSize: 12,
            letterSpacing: .4,
          ),
        ),
      ],
    );
  }
}
