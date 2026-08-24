import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'config/routes/routes.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'widgets/namma_background.dart';

class NammaStockApp extends StatelessWidget {
  const NammaStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      child: MaterialApp.router(
        title: 'Namma Stock',
        theme: appTheme,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => ColoredBox(
          color: AppColors.backgroundBase,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const NammaBackground(),
              ?child,
            ],
          ),
        ),
      ),
    );
  }
}
