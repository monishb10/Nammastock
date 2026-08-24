import 'dart:io';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../widgets/namma_background.dart';
import 'select_bill_category_screen.dart';

class ScanBillScreen extends StatefulWidget {
  const ScanBillScreen({super.key});

  @override
  State<ScanBillScreen> createState() => _ScanBillScreenState();
}

class _ScanBillScreenState extends State<ScanBillScreen> {
  String? _scannedImagePath;

  Future<void> _scanBill() async {
    try {
      final result = await CunningDocumentScanner.getPictures(
        noOfPages: 1,
        scannerSource: ScannerSource.camera,
        androidScannerMode: AndroidScannerMode.full,
      );

      if (result != null && result.isNotEmpty) {
        setState(() {
          _scannedImagePath = result.first;
        });
      }
    } catch (_) {
      // Keep the user on the same screen if scanning is cancelled or fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
        ),
        title: Text(
          'Scan Bill',
          style: GoogleFonts.poppins(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: NammaBackground(showWatermark: true)),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.qr_code_scanner_rounded, size: 72, color: AppColors.primaryDark),
                    const SizedBox(height: 18),
                    Text(
                      'Bill scanning is ready for the next OCR integration step.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 13.5, height: 1.5),
                    ),
                    if (_scannedImagePath != null) ...[
                      const SizedBox(height: 22),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.file(
                          File(_scannedImagePath!),
                          width: double.infinity,
                          height: 240,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (_scannedImagePath == null) {
                            await _scanBill();
                            return;
                          }

                          await Navigator.of(context).push<String?>(
                            MaterialPageRoute(builder: (_) => SelectBillCategoryScreen(scannedImagePath: _scannedImagePath)),
                          );
                        },
                        icon: const Icon(Icons.camera_alt_rounded),
                        label: Text('Continue to Bills', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
