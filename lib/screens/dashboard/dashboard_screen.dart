import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../config/routes/routes.dart';
import '../../core/constants/app_colors.dart';
import '../dashboard/models/dashboard_item.dart';
import 'widgets/custom_drawer.dart';
import 'widgets/dashboard_card.dart';
import 'widgets/voice_button.dart';
import '../../widgets/namma_background.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _openScanner(BuildContext context) async {
    try {
      final result = await CunningDocumentScanner.getPictures(
        noOfPages: 1,
        scannerSource: ScannerSource.camera,
        androidScannerMode: AndroidScannerMode.full,
      );

      if (result != null && result.isNotEmpty && context.mounted) {
        final scannedImagePath = result.first;
        await context.push(AppRoutes.selectBillCategory, extra: scannedImagePath);
      }
    } catch (_) {
      // User cancelled or scanner failed; remain on dashboard
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      DashboardItem(
        title: 'Vendors List',
        subtitle: 'Create and manage your own categories and add items',
        icon: Icons.shopping_basket_rounded,
        routePath: AppRoutes.vendorList,
      ),
      DashboardItem(
        title: 'Regular List',
        subtitle: 'Make simple shopping checklists',
        icon: Icons.checklist_rounded,
        routePath: AppRoutes.regularList,
      ),
      DashboardItem(
        title: 'My Lists',
        subtitle: 'View, edit and manage saved lists',
        icon: Icons.folder_open_rounded,
        routePath: AppRoutes.myList,
      ),
      DashboardItem(
        title: 'Cash Flow',
        subtitle: 'Track categories and expenses',
        icon: Icons.bar_chart_rounded,
        routePath: AppRoutes.cashFlow,
      ),
      DashboardItem(
        title: 'My Bills',
        subtitle: 'Review saved receipt entries',
        icon: Icons.receipt_long_rounded,
        routePath: AppRoutes.myBills,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const CustomDrawer(),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 360 ? 14.0 : 20.0;

            return Stack(
              children: [
                const Positioned.fill(child: NammaBackground(showWatermark: true)),
                SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(padding, 10, padding, 96),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Builder(
                            builder: (context) => IconButton(
                              onPressed: () => Scaffold.of(context).openDrawer(),
                              icon: const Icon(Icons.menu_rounded, color: AppColors.text, size: 28),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.notifications_none_rounded, color: AppColors.text, size: 28),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Image.asset(
                        'lib/images/last.jpeg',
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Namma Stock',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.playfairDisplay(
                          color: AppColors.text,
                          fontSize: constraints.maxWidth < 340 ? 30 : 34,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Make your list with Namma stock',
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: AppColors.mutedText,
                            fontSize: constraints.maxWidth < 340 ? 11 : 12,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.0,
                        ),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return DashboardCard(
                            item: item,
                            onTap: () => context.push(item.routePath),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Powered by',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'lib/images/Jerryy2.png',
                                  width: 18,
                                  height: 18,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "Jerryy's",
                                  style: GoogleFonts.poppins(
                                    color: AppColors.primaryDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  bottom: 18,
                  child: FloatingActionButton(
                    onPressed: () => _openScanner(context),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    child: const Icon(Icons.camera_alt_rounded, size: 28),
                  ),
                ),
                Positioned(
                  right: 18,
                  bottom: 18,
                  child: const VoiceButton(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
