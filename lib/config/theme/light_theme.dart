import 'package:flutter/material.dart';

import 'colors.dart';
import 'text_styles.dart';

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.card,
    onPrimary: Colors.white,
    onSurface: AppColors.text,
  ),
  scaffoldBackgroundColor: AppColors.background,
  textTheme: AppTextStyles.textTheme,
  cardTheme: CardThemeData(
    color: AppColors.card,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: Color(0xFFE3F0DC)),
    ),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: AppColors.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: Color(0xFFE3F0DC)),
    ),
  ),
);
