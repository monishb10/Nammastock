import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../config/routes/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../models/bill_category_model.dart';
import '../../models/bill_image_model.dart';
import '../../services/bill_category_service.dart';
import '../../services/bill_image_service.dart';
import '../../widgets/namma_background.dart';

class SelectBillCategoryScreen extends StatefulWidget {
  const SelectBillCategoryScreen({super.key, this.scannedImagePath});

  final String? scannedImagePath;

  @override
  State<SelectBillCategoryScreen> createState() => _SelectBillCategoryScreenState();
}

class _SelectBillCategoryScreenState extends State<SelectBillCategoryScreen> {
  final BillCategoryService _service = BillCategoryService();
  final TextEditingController _nameController = TextEditingController();

  String? _selectedId;
  bool _isLoading = true;
  bool _isUploading = false;
  List<BillCategoryModel> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
    });
    try {
      _categories = await _service.getCategories();
    } catch (e) {
      debugPrint('Failed loading bill categories: $e');
      _categories = [];
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  final BillImageService _imageService = BillImageService();

  Future<void> _saveCapturedImageToCategory(String categoryId) async {
    final imagePath = widget.scannedImagePath;
    if (imagePath == null || imagePath.isEmpty) {
      return;
    }

    final file = File(imagePath);
    final imageUrl = await _imageService.uploadBillImage(categoryId: categoryId, file: file);
    final billImage = BillImageModel.create(
      categoryId: categoryId,
      imageUrl: imageUrl,
      uploadedBy: _imageService.currentUserId,
    );
    await _imageService.saveBillImage(categoryId, billImage);
  }

  Future<void> _openCategoryDetail(BillCategoryModel category) async {
    if (!mounted) {
      return;
    }

    context.go(
      AppRoutes.billCategoryDetail,
      extra: <String, Object?>{'category': category, 'fromScan': true},
    );
  }

  Future<void> _openCreatedCategoryDetail(BillCategoryModel category) async {
    if (!mounted) {
      return;
    }

    context.go(
      AppRoutes.billCategoryDetail,
      extra: <String, Object?>{'category': category, 'fromScan': true},
    );
  }

  Future<void> _createCategoryDialog() async {
    final result = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Bill Category'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(hintText: 'Category name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_nameController.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) {
      return;
    }

    try {
      final category = BillCategoryModel.create(
        categoryName: result,
        createdBy: _service.currentUserId,
      );
      await _service.createCategory(category);
      _selectedId = category.id;
      _nameController.clear();
      await _loadCategories();

      if (widget.scannedImagePath != null && widget.scannedImagePath!.isNotEmpty) {
        await _saveCapturedImageToCategory(category.id);
      }

      if (!mounted) {
        return;
      }

      await _openCreatedCategoryDetail(category);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to create category: $e')));
      }
    }
  }

  Future<void> _uploadImageAndOpenCategory() async {
    if (_selectedId == null || widget.scannedImagePath == null) {
      return;
    }

    setState(() => _isUploading = true);
    try {
      final file = File(widget.scannedImagePath!);
      final imageUrl = await _imageService.uploadBillImage(categoryId: _selectedId!, file: file);
      final billImage = BillImageModel.create(
        categoryId: _selectedId!,
        imageUrl: imageUrl,
        uploadedBy: _imageService.currentUserId,
      );
      await _imageService.saveBillImage(_selectedId!, billImage);

      final selectedCategory = _categories.firstWhere(
        (category) => category.id == _selectedId,
        orElse: () => BillCategoryModel(
          id: _selectedId!,
          categoryName: 'Selected bill',
          createdAt: DateTime.now(),
          createdBy: _service.currentUserId,
          color: '#8BC34A',
          icon: 'receipt_long_rounded',
        ),
      );

      if (!mounted) {
        return;
      }

      await _openCategoryDetail(selectedCategory);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to upload image: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categories;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text('Save Bill', style: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: NammaBackground(showWatermark: true)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                children: [
                  Text(
                    'Where do you want to save this bill?',
                    style: GoogleFonts.poppins(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : categories.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('No Categories Found', style: GoogleFonts.poppins(color: AppColors.mutedText)),
                                    const SizedBox(height: 12),
                                    FilledButton(
                                      onPressed: _createCategoryDialog,
                                      child: const Text('Create Category'),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                itemCount: categories.length + 1,
                                itemBuilder: (context, index) {
                                  if (index < categories.length) {
                                    final cat = categories[index];
                                    final selected = _selectedId == cat.id;
                                    return Card(
                                      color: selected ? AppColors.primary.withValues(alpha: 0.12) : AppColors.card,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      margin: const EdgeInsets.symmetric(vertical: 6),
                                      child: ListTile(
                                        title: Text(cat.categoryName, style: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w600)),
                                        onTap: () => setState(() => _selectedId = cat.id),
                                        trailing: selected ? Icon(Icons.check_circle, color: AppColors.primary) : null,
                                      ),
                                    );
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: ListTile(
                                      title: Text('+ Create New Category', style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w600)),
                                      onTap: _createCategoryDialog,
                                    ),
                                  );
                                },
                              ),
                  ),

                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('Cancel', style: GoogleFonts.poppins(color: AppColors.text)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: (_selectedId == null || widget.scannedImagePath == null || _isUploading)
                              ? null
                              : _uploadImageAndOpenCategory,
                          child: Text(
                            _isUploading ? 'Uploading...' : 'Continue',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
