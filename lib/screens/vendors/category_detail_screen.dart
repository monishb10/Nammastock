import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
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
import '../../widgets/product_tile.dart';

class CategoryDetailScreen extends ConsumerStatefulWidget {
  const CategoryDetailScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  Future<void> _showEditProductDialog(BuildContext context, Product product, Category category) async {
    final controller = TextEditingController(text: product.name);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Product'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Product Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) {
      return;
    }

    await ref.read(categoryProvider.notifier).updateProduct(category.id, product.id, name: result);
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _showDeleteProductDialog(BuildContext context, Category category, Product product) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this product?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) {
      return;
    }

    await ref.read(categoryProvider.notifier).removeProduct(category.id, product.id);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryProvider);
    final category = categories.where((item) => item.id == widget.categoryId).firstOrNull;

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
          category.name,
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
                    'Select the products you need for your next list.',
                    style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 13.5),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ReorderableListView.builder(
                      itemCount: category.products.length,
                      onReorderItem: (oldIndex, newIndex) async {
                        await ref.read(categoryProvider.notifier).reorderProducts(category.id, oldIndex, newIndex);
                        if (mounted) {
                          setState(() {});
                        }
                      },
                      itemBuilder: (context, index) {
                        final product = category.products[index];
                        return ReorderableDelayedDragStartListener(
                          key: ValueKey(product.id),
                          index: index,
                          child: ProductTile(
                            product: product,
                            onToggle: () => _toggleProductSelection(category.id, product.id),
                            onEdit: () => _showEditProductDialog(context, product, category),
                            onDelete: () => _showDeleteProductDialog(context, category, product),
                            onReorder: () {},
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (selectedProducts.isEmpty) {
                          return;
                        }
                        _showChooseShoppingListSheet(context, category, selectedProducts);
                      },
                      icon: const Icon(Icons.playlist_add_check_rounded),
                      label: Text('Make List', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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

  Future<void> _toggleProductSelection(String categoryId, String productId) async {
    try {
      await ref.read(categoryProvider.notifier).toggleProductSelection(categoryId, productId);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save that change.')),
        );
      }
    }
  }

  Future<void> _showChooseShoppingListSheet(BuildContext context, Category category, List<Product> selectedProducts) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Add Selected Items',
                    style: GoogleFonts.poppins(
                      color: AppColors.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                Expanded(
                  child: Consumer(
                    builder: (context, innerRef, child) {
                      final listsAsync = innerRef.watch(shoppingListProvider);
                      return listsAsync.when(
                        data: (lists) {
                          if (lists.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  'No shopping lists yet. Create one to save selected products.',
                                  style: GoogleFonts.poppins(color: AppColors.mutedText),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }

                          return ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                            itemCount: lists.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final list = lists[index];
                              return ListTile(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                tileColor: AppColors.background,
                                title: Text(list.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  '${list.items.length} items',
                                  style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 12),
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                                onTap: () async {
                                  final contextToUse = sheetContext;
                                  await innerRef.read(shoppingListProvider.notifier).appendItems(list, selectedProducts);
                                  if (contextToUse.mounted) {
                                    Navigator.of(contextToUse).pop();
                                    ScaffoldMessenger.of(contextToUse).showSnackBar(
                                      const SnackBar(content: Text('Items Added Successfully')),
                                    );
                                  }
                                },
                              );
                            },
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (error, stackTrace) => Center(child: Text(error.toString())),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _showCreateShoppingListDialog(context, sheetContext, category, selectedProducts),
                        icon: const Icon(Icons.add_rounded),
                        label: Text('Create New Shopping List', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text('Cancel', style: GoogleFonts.poppins(color: AppColors.primary)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCreateShoppingListDialog(
    BuildContext context,
    BuildContext sheetContext,
    Category category,
    List<Product> selectedProducts,
  ) async {
    final controller = TextEditingController();
    final listName = await showDialog<String?>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Shopping List'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Shopping List Name'),
            autofocus: true,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) {
                  return;
                }
                Navigator.of(dialogContext).pop(name);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    if (listName == null || listName.isEmpty) {
      return;
    }

    final uniqueProducts = selectedProducts.fold<List<Product>>([], (acc, product) {
      if (!acc.any((item) => item.name.toLowerCase() == product.name.toLowerCase())) {
        acc.add(product);
      }
      return acc;
    });

    if (uniqueProducts.isEmpty) {
      return;
    }

    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final newList = ShoppingListModel.create(
      title: listName,
      items: uniqueProducts.map((product) => product.name).toList(),
      itemDetails: uniqueProducts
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

    try {
      final popContext = sheetContext;
      final navContext = context;
      Navigator.of(popContext).pop();
      ScaffoldMessenger.of(popContext).showSnackBar(
        const SnackBar(content: Text('Shopping List is being saved')),
      );
      if (navContext.mounted) {
        navContext.pop();
      }
      unawaited(
        ref.read(shoppingListProvider.notifier).createList(newList).catchError((error) {
          final saveContext = context;
          if (saveContext.mounted) {
            ScaffoldMessenger.of(saveContext).showSnackBar(
              SnackBar(content: Text('Unable to save shopping list: $error')),
            );
          }
        }),
      );
    } catch (error) {
      if (sheetContext.mounted) {
        ScaffoldMessenger.of(sheetContext).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

}
