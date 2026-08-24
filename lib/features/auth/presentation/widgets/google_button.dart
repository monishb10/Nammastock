import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../services/auth_service.dart';
import '../../../../config/routes/routes.dart';

class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () async {
          try {
            await AuthService().signInWithGoogle();
            if (context.mounted) {
              context.go(AppRoutes.dashboard);
            }
          } catch (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(error is Exception ? error.toString() : 'Google sign-in failed.')),
              );
            }
          }
        },
        icon: const _GoogleMark(),
        label: Text(
          AppStrings.continueWithGoogle,
          style: GoogleFonts.poppins(
            color: AppColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.card,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return Text(
      'G',
      style: GoogleFonts.poppins(
        color: const Color(0xFF4285F4),
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
