import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

import '../../config/routes/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../models/bill_category_model.dart';
import '../../services/bill_category_service.dart';
import '../../widgets/namma_background.dart';

class MyBillsScreen extends StatefulWidget {
  const MyBillsScreen({super.key, this.returnToDashboard = false});

  final bool returnToDashboard;

  @override
  State<MyBillsScreen> createState() => _MyBillsScreenState();
}

class _MyBillsScreenState extends State<MyBillsScreen> {
  final BillCategoryService _service = BillCategoryService();
  bool _isLoading = true;
  String? _error;
  List<BillCategoryModel> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    if (_categories.isEmpty) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final categories = await _service.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Unable to load your bill categories.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteCategory(BillCategoryModel category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete this bill?'),
          content: const Text('This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      final previous = List<BillCategoryModel>.from(_categories);
      setState(() {
        _categories = _categories.where((item) => item.id != category.id).toList();
      });
      try {
        await _service.deleteCategory(category.id);
      } catch (e) {
        if (mounted) {
          setState(() => _categories = previous);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.returnToDashboard,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.returnToDashboard) {
          context.go(AppRoutes.dashboard);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            onPressed: () {
              if (widget.returnToDashboard) {
                context.go(AppRoutes.dashboard);
              } else {
                context.pop();
              }
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
          ),
          title: Text(
            'My Bills',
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
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 14),
                            ),
                          ),
                        )
                      : _categories.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.receipt_long_rounded, size: 72, color: AppColors.primaryDark),
                                    const SizedBox(height: 18),
                                    Text(
                                      'No Bills Yet',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Scan a bill to see it appear here.',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 13.5, height: 1.5),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.25,
                              ),
                              itemCount: _categories.length,
                              itemBuilder: (context, index) {
                                final category = _categories[index];
                                return Card(
                                  clipBehavior: Clip.antiAlias,
                                  color: AppColors.card,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  child: Stack(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          context.push(AppRoutes.billCategoryDetail, extra: category);
                                        },
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            final imageSize = math.min(constraints.maxWidth * 0.46, constraints.maxHeight * 0.36);

                                            return Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Align(
                                                    alignment: Alignment.center,
                                                    child: SizedBox(
                                                      width: imageSize,
                                                      height: imageSize,
                                                      child: Image.asset(
                                                        'lib/images/last.jpeg',
                                                        fit: BoxFit.contain,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Flexible(
                                                    child: Text(
                                                      category.categoryName,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      textAlign: TextAlign.center,
                                                      style: GoogleFonts.poppins(
                                                        color: AppColors.text,
                                                        fontWeight: FontWeight.w600,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'delete') {
                                              _deleteCategory(category);
                                            }
                                          },
                                          itemBuilder: (BuildContext context) => [
                                            const PopupMenuItem<String>(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                                  SizedBox(width: 8),
                                                  Text('Delete', style: TextStyle(color: Colors.red)),
                                                ],
                                              ),
                                            ),
                                          ],
                                          icon: const Icon(Icons.more_vert, size: 20, color: AppColors.mutedText),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(minWidth: 100),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
