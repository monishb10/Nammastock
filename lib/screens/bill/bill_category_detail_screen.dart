import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../config/routes/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../models/bill_category_model.dart';
import '../../models/bill_image_model.dart';
import '../../services/bill_image_service.dart';
import '../../widgets/namma_background.dart';

class BillCategoryDetailScreen extends StatefulWidget {
  const BillCategoryDetailScreen({super.key, required this.category, this.returnToMyBills = false});

  final BillCategoryModel category;
  final bool returnToMyBills;

  @override
  State<BillCategoryDetailScreen> createState() => _BillCategoryDetailScreenState();
}

class _BillCategoryDetailScreenState extends State<BillCategoryDetailScreen> {
  final BillImageService _imageService = BillImageService();

  Future<void> _deleteImage(BillImageModel image) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bill Image'),
        content: const Text('Delete this bill image from Firestore?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _imageService.deleteImage(widget.category.id, image.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to delete image: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.returnToMyBills,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          context.go(AppRoutes.myBills, extra: true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            onPressed: () {
              if (widget.returnToMyBills) {
                context.go(AppRoutes.myBills, extra: true);
              } else {
                context.pop();
              }
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
          ),
          title: Text(
            widget.category.categoryName,
            style: GoogleFonts.poppins(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            const Positioned.fill(child: NammaBackground(showWatermark: true)),
            StreamBuilder<List<BillImageModel>>(
              stream: _imageService.watchImages(widget.category.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final images = snapshot.data ?? [];
                if (images.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('No images yet.', style: GoogleFonts.poppins(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          Text(
                            'Upload a bill image to see it here.',
                            style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: images.length,
                    itemBuilder: (context, index) {
                      final billImage = images[index];
                      return Stack(
                        children: [
                          GestureDetector(
                            onTap: () {
                              context.push(AppRoutes.billImageViewer, extra: billImage);
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.network(
                                billImage.imageUrl,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) {
                                    return child;
                                  }
                                  return Container(
                                    color: AppColors.background,
                                    child: const Center(child: CircularProgressIndicator()),
                                  );
                                },
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: IconButton(
                                onPressed: () => _deleteImage(billImage),
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                                iconSize: 18,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class BillImageFullScreen extends StatelessWidget {
  const BillImageFullScreen({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.network(imageUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
