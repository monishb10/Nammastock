import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/regular_item.dart';
import '../../providers/regular_list_provider.dart';
import '../../widgets/custom_checkbox.dart';
import '../../widgets/namma_background.dart';

class RegularListScreen extends ConsumerStatefulWidget {
  const RegularListScreen({super.key});

  @override
  ConsumerState<RegularListScreen> createState() => _RegularListScreenState();
}

class _RegularListScreenState extends ConsumerState<RegularListScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(regularListProvider);
    final displayItems = [
      ...items.where((item) => !item.isChecked),
      ...items.where((item) => item.isChecked),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
        ),
        title: Text(
          'Regular List',
          style: GoogleFonts.poppins(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.text),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'clear', child: Text('Clear All')),
            ],
            onSelected: (value) {
              if (value == 'clear') {
                ref.read(regularListProvider.notifier).clear();
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: NammaBackground(showWatermark: true)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            decoration: const InputDecoration(
                              hintText: 'Add new item',
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.add_circle_outline_rounded),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ref.read(regularListProvider.notifier).addItem(_controller.text);
                            _controller.clear();
                          },
                          icon: const Icon(Icons.add_rounded, color: AppColors.primaryDark),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: Text(
                              'Add items to build your temporary checklist.',
                              style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 13.5),
                            ),
                          )
                        : ReorderableListView(
                            children: [
                              for (final item in displayItems)
                                _buildItemTile(context, item),
                            ],
                            onReorderItem: (oldIndex, newIndex) {
                              if (oldIndex < newIndex) {
                                newIndex -= 1;
                              }
                              final reorderedItems = [...displayItems];
                              final item = reorderedItems.removeAt(oldIndex);
                              reorderedItems.insert(newIndex, item);
                              ref.read(regularListProvider.notifier).reorderItemsById(
                                    reorderedItems.map((item) => item.id).toList(),
                                  );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.home_rounded),
                      label: Text('Back To Home', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.text,
                        side: const BorderSide(color: AppColors.border),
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

  Widget _buildItemTile(BuildContext context, RegularItem item) {
    void toggleItem() {
      unawaited(_toggleItem(item.id));
    }
    return GestureDetector(
      key: ValueKey(item.id),
      behavior: HitTestBehavior.opaque,
      onTap: toggleItem,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            CustomCheckbox(
              value: item.isChecked,
              onChanged: (_) => toggleItem(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _itemLabel(item),
                style: GoogleFonts.poppins(
                  color: AppColors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  decoration: item.isChecked ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            IconButton(
              onPressed: () => ref.read(regularListProvider.notifier).deleteItem(item.id),
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.primaryDark),
            ),
          ],
        ),
      ),
    );
  }

  String _itemLabel(RegularItem item) {
    if (item.quantity == null || item.unit.isEmpty) {
      return item.name;
    }
    return '${item.quantity} ${item.unit} ${item.name}';
  }

  Future<void> _toggleItem(String id) async {
    try {
      await ref.read(regularListProvider.notifier).toggleItem(id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save that change.')),
        );
      }
    }
  }
}
