import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../models/shopping_list.dart';
import '../../providers/category_provider.dart';
import '../../providers/shopping_list_provider.dart';
import '../../widgets/namma_background.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MakeListScreen extends ConsumerWidget {
  const MakeListScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider);
    final category = categories.where((item) => item.id == categoryId).firstOrNull;

    if (category == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
              leading: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
              ),
        ),
        body: Stack(
          children: [
            const Positioned.fill(child: NammaBackground(showWatermark: true)),
            const Center(child: Text('Category not found')),
          ],
        ),
      );
    }

    final selectedProducts = category.products.where((product) => product.isSelected).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
            ),
        title: Text(
          'Make List',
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: GoogleFonts.poppins(
                      color: AppColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create the shopping list and save it to your lists instantly.',
                    style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 13.5),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      children: selectedProducts.map((product) => _buildItem(product)).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: selectedProducts.isEmpty
                          ? null
                          : () async {
                              final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
                              final list = ShoppingListModel.create(
                                title: category.name,
                                items: selectedProducts.map((product) => product.name).toList(),
                                itemDetails: selectedProducts
                                    .map((product) => {
                                          'productName': product.name,
                                          'quantity': 1,
                                          'unit': '',
                                          'notes': '',
                                        })
                                    .toList(),
                                categoryId: category.id,
                                categoryName: category.name,
                                userId: userId,
                              );
                              final messenger = ScaffoldMessenger.of(context);
                              unawaited(
                                ref.read(shoppingListProvider.notifier).createList(list).catchError((error) {
                                  messenger.showSnackBar(SnackBar(content: Text(error.toString())));
                                }),
                              );
                              if (context.mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('List is being saved')),
                                );
                                if (context.canPop()) {
                                  context.pop();
                                }
                                if (context.canPop()) {
                                  context.pop();
                                }
                              }
                            },
                      icon: const Icon(Icons.save_alt_rounded),
                      label: Text('Save List', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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
        ],
      ),
    );
  }

  Widget _buildItem(Product product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: AppColors.primaryDark),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              product.name,
              style: GoogleFonts.poppins(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

extension on Iterable<Category> {
  Category? get firstOrNull => isEmpty ? null : first;
}
