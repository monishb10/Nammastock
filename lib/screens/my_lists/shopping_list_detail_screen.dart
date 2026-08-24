import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/shopping_list.dart';
import '../../providers/shopping_list_provider.dart';
import '../../widgets/namma_background.dart';

class ShoppingListDetailScreen extends ConsumerWidget {
  const ShoppingListDetailScreen({super.key, required this.listId});

  final String listId;

  static const List<String> _unitOptions = [
    'Saram',
    'Jar',
    'Piece',
    'Packet',
    'Box',
    'Bundle',
    'Kg',
  ];

  static const List<String> _kgFractions = ['1/4', '1/2', '3/4'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(shoppingListProvider);
    final currentList = listsAsync.whenOrNull(
      data: (lists) => lists.where((item) => item.id == listId).firstOrNull,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
        ),
        title: Text(
          currentList?.title ?? 'My List',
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
            child: listsAsync.when(
              data: (lists) {
                final list = currentList ?? lists.where((item) => item.id == listId).firstOrNull;
                if (list == null) {
                  return const Center(child: Text('List not found'));
                }

                final itemRows = _normalizeItemRows(list);

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (itemRows.isEmpty)
                        Text('No products in this list.', style: GoogleFonts.poppins(color: AppColors.mutedText))
                      else
                        ...itemRows.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final productName = item['productName'] as String? ?? 'Item';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_outline_rounded, color: AppColors.primaryDark),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    productName,
                                    style: GoogleFonts.poppins(color: AppColors.text, fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(left: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _updateQuantity(context, ref, list, index),
                                    child: Text(
                                      'Qty: ${_displayQuantityText(item)}',
                                      style: GoogleFonts.poppins(
                                        color: AppColors.primaryDark,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _selectUnit(context, ref, list, index),
                                    child: Text(
                                      _displayUnit(item),
                                      style: GoogleFonts.poppins(
                                        color: AppColors.primaryDark,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
              error: (error, stackTrace) => Center(child: Text(error.toString())),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectUnit(BuildContext context, WidgetRef ref, ShoppingListModel list, int index) async {
    final normalizedDetails = _normalizeItemRows(list);
    if (index >= normalizedDetails.length) {
      return;
    }

    final currentItem = Map<String, dynamic>.from(normalizedDetails[index]);
    final currentUnit = _resolveUnit(currentItem);

    final modalContext = context;
    final selectedUnit = await showModalBottomSheet<String>(
      context: modalContext,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _unitOptions.map((unit) {
              final isSelected = unit == currentUnit;
              return ListTile(
                title: Text(unit, style: GoogleFonts.poppins()),
                trailing: isSelected ? const Icon(Icons.check_rounded) : null,
                onTap: () => Navigator.of(sheetContext).pop(unit),
              );
            }).toList(),
          ),
        );
      },
    );

    if (selectedUnit == null || !modalContext.mounted) {
      return;
    }

    final updatedDetails = [...normalizedDetails];
    final item = Map<String, dynamic>.from(updatedDetails[index]);
    item['productName'] = item['productName'] ?? list.items[index] ?? '';
    item['unit'] = selectedUnit;

    if (selectedUnit == 'Kg') {
      item['wholeQuantity'] = _readWholeQuantity(item['wholeQuantity'] ?? item['quantity']) ?? 1;
      item['fraction'] = _readFraction(item['fraction']) ?? '';
      item['quantity'] = item['wholeQuantity'] as int? ?? 1;
      updatedDetails[index] = item;
      await ref.read(shoppingListProvider.notifier).updateListOptimistic(
        list.copyWith(itemDetails: updatedDetails, updatedAt: DateTime.now()),
      );
      await _pickKgQuantity(context, ref, list, index, updatedDetails[index]);
      return;
    }

    final nextQuantity = _readWholeQuantity(item['wholeQuantity'] ?? item['quantity']) ?? 1;
    item['quantity'] = nextQuantity;
    item['wholeQuantity'] = null;
    item['fraction'] = '';
    updatedDetails[index] = item;

    await ref.read(shoppingListProvider.notifier).updateListOptimistic(
      list.copyWith(itemDetails: updatedDetails, updatedAt: DateTime.now()),
    );
  }

  Future<void> _updateQuantity(BuildContext context, WidgetRef ref, ShoppingListModel list, int index) async {
    final normalizedDetails = _normalizeItemRows(list);
    if (index >= normalizedDetails.length) {
      return;
    }

    final currentItem = Map<String, dynamic>.from(normalizedDetails[index]);
    final unit = _resolveUnit(currentItem);

    if (unit == 'Kg') {
      await _pickKgQuantity(context, ref, list, index, currentItem);
      return;
    }

    final currentQuantity = _readPositiveInt(currentItem['quantity']) ?? 1;
    final controller = TextEditingController(text: currentQuantity.toString());

    final dialogContext = context;
    final result = await showDialog<String>(
      context: dialogContext,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit Quantity', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
            decoration: InputDecoration(hintText: 'Quantity for $unit'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty) {
                  return;
                }
                final parsed = int.tryParse(value);
                if (parsed == null || parsed < 1) {
                  return;
                }
                Navigator.of(dialogContext).pop(value);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == null || !dialogContext.mounted) {
      return;
    }

    final newQuantity = int.tryParse(result.trim());
    if (newQuantity == null || newQuantity < 1) {
      return;
    }

    final updatedDetails = [...normalizedDetails];
    final item = Map<String, dynamic>.from(updatedDetails[index]);
    item['productName'] = item['productName'] ?? list.items[index] ?? '';
    item['unit'] = unit;
    item['quantity'] = newQuantity;
    item['wholeQuantity'] = null;
    item['fraction'] = '';
    updatedDetails[index] = item;

    await ref.read(shoppingListProvider.notifier).updateListOptimistic(
      list.copyWith(itemDetails: updatedDetails, updatedAt: DateTime.now()),
    );
  }

  Future<void> _pickKgQuantity(BuildContext context, WidgetRef ref, ShoppingListModel list, int index, Map<String, dynamic> currentItem) async {
    final kgOptions = ['1/4', '1/2', '3/4', '1', '2', '3', 'Custom'];
    final kgContext = context;
    final selectedPreset = await showModalBottomSheet<String>(
      context: kgContext,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: kgOptions.map((option) {
              return ListTile(
                title: Text(option, style: GoogleFonts.poppins()),
                onTap: () => Navigator.of(sheetContext).pop(option),
              );
            }).toList(),
          ),
        );
      },
    );

    if (selectedPreset == null || !kgContext.mounted) {
      return;
    }

    if (selectedPreset == 'Custom') {
      final whole = _readPositiveInt(currentItem['wholeQuantity'] ?? currentItem['quantity']) ?? 1;
      final wholeController = TextEditingController(text: whole.toString());
      final customContext = context;
      final fractionResult = await showDialog<String>(
        context: customContext,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text('Custom Kg', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: wholeController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Whole quantity'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['1/4', '1/2', '3/4'].map((fraction) {
                    return ChoiceChip(
                      label: Text(fraction, style: GoogleFonts.poppins()),
                      selected: false,
                      onSelected: (_) {
                        Navigator.of(dialogContext).pop(fraction);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      );

      if (fractionResult == null || !customContext.mounted) {
        return;
      }

      final enteredWhole = int.tryParse(wholeController.text.trim());
      if (enteredWhole == null || enteredWhole < 1) {
        return;
      }

      final updatedDetails = [..._normalizeItemRows(list)];
      final item = Map<String, dynamic>.from(updatedDetails[index]);
      item['productName'] = item['productName'] ?? list.items[index] ?? '';
      item['unit'] = 'Kg';
      item['wholeQuantity'] = enteredWhole;
      item['fraction'] = fractionResult;
      item['quantity'] = enteredWhole;
      updatedDetails[index] = item;

      await ref.read(shoppingListProvider.notifier).updateListOptimistic(
        list.copyWith(itemDetails: updatedDetails, updatedAt: DateTime.now()),
      );
      return;
    }

    final updatedDetails = [..._normalizeItemRows(list)];
    final item = Map<String, dynamic>.from(updatedDetails[index]);
    item['productName'] = item['productName'] ?? list.items[index] ?? '';
    item['unit'] = 'Kg';
    if (selectedPreset == '1/4' || selectedPreset == '1/2' || selectedPreset == '3/4') {
      item['wholeQuantity'] = 0;
      item['fraction'] = selectedPreset;
      item['quantity'] = 0;
    } else {
      final presetWhole = int.tryParse(selectedPreset) ?? 1;
      item['wholeQuantity'] = presetWhole;
      item['fraction'] = '';
      item['quantity'] = presetWhole;
    }
    updatedDetails[index] = item;

    await ref.read(shoppingListProvider.notifier).updateListOptimistic(
      list.copyWith(itemDetails: updatedDetails, updatedAt: DateTime.now()),
    );
  }

  String _displayQuantityText(Map<String, dynamic> item) {
    final unit = _resolveUnit(item);
    if (unit != 'Kg') {
      return '${_readPositiveInt(item['quantity']) ?? 1}';
    }

    final whole = _readPositiveInt(item['wholeQuantity'] ?? item['quantity']) ?? 0;
    final fraction = _readFraction(item['fraction']);
    if (fraction != null && fraction.isNotEmpty) {
      return whole > 0 ? '$whole $fraction' : fraction;
    }
    return '$whole';
  }

  String _displayUnit(Map<String, dynamic> item) {
    final unit = _resolveUnit(item);
    return unit == 'Kg' ? 'Kg' : unit;
  }

  List<Map<String, dynamic>> _normalizeItemRows(ShoppingListModel list) {
    final items = list.items;
    final detailList = list.itemDetails.map((item) => Map<String, dynamic>.from(item)).toList();

    final normalized = <Map<String, dynamic>>[];
    for (var i = 0; i < items.length; i++) {
      final rawItem = i < detailList.length ? detailList[i] : <String, dynamic>{};
      final unit = _resolveUnit(rawItem);
      final rawWhole = _readPositiveInt(rawItem['wholeQuantity'] ?? rawItem['quantity']) ?? 1;
      final rawFraction = _readFraction(rawItem['fraction']);

      final normalizedItem = {
        'productName': (rawItem['productName'] ?? items[i] ?? '').toString(),
        'unit': unit,
        'quantity': unit == 'Kg' ? rawWhole : _readPositiveInt(rawItem['quantity']) ?? 1,
        'wholeQuantity': unit == 'Kg' ? rawWhole : null,
        'fraction': unit == 'Kg' && rawFraction != null && rawFraction.isNotEmpty ? rawFraction : '',
        'notes': (rawItem['notes'] ?? '').toString(),
      };
      normalized.add(normalizedItem);
    }

    return normalized;
  }

  String _resolveUnit(Map<String, dynamic> item) {
    final unit = (item['unit'] ?? '').toString().trim();
    return _unitOptions.contains(unit) ? unit : 'Piece';
  }

  int? _readPositiveInt(Object? value) {
    if (value is int) {
      return value > 0 ? value : 1;
    }
    if (value is num) {
      return value > 0 ? value.toInt() : 1;
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed != null && parsed > 0 ? parsed : 1;
    }
    return 1;
  }

  int? _readWholeQuantity(Object? value) {
    if (value is int) {
      return value > 0 ? value : 1;
    }
    if (value is num) {
      return value > 0 ? value.toInt() : 1;
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed != null && parsed > 0 ? parsed : 1;
    }
    return 1;
  }

  String? _readFraction(Object? value) {
    if (value is String) {
      final fraction = value.trim();
      return _kgFractions.contains(fraction) ? fraction : '';
    }
    return '';
  }
}

extension on Iterable<ShoppingListModel> {
  ShoppingListModel? get firstOrNull => isEmpty ? null : first;
}
