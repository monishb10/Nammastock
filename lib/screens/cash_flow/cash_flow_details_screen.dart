import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/cash_flow_model.dart';
import '../../models/shopping_list.dart';
import '../../providers/cash_flow_provider.dart';
import '../../repositories/shopping_list_repository.dart';
import '../../widgets/namma_background.dart';

class CashFlowDetailsScreen extends ConsumerStatefulWidget {
  const CashFlowDetailsScreen({super.key, required this.entry});

  final CashFlowModel entry;

  @override
  ConsumerState<CashFlowDetailsScreen> createState() => _CashFlowDetailsScreenState();
}

class _CashFlowDetailsScreenState extends ConsumerState<CashFlowDetailsScreen> {
  late final ShoppingListRepository _shoppingListRepository;
  late final CashFlowProvider _cashFlowProvider;
  late CashFlowModel _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
    _shoppingListRepository = ShoppingListRepository();
    _cashFlowProvider = ref.read(cashFlowProvider);
  }

  Future<void> _editAmount() async {
    final controller = TextEditingController(text: _entry.amount.toString());
    final result = await showDialog<String?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Amount'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'Enter amount'),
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

    final amount = double.tryParse(result);
    if (amount == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid numeric amount.')));
      }
      return;
    }

    await _cashFlowProvider.updateAmount(_entry.id, amount);
    if (mounted) {
      setState(() => _entry = _entry.copyWith(amount: amount));
    }
  }

  Future<void> _deleteEntry() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Cash Flow'),
        content: const Text('Delete this cash flow entry?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed == true) {
      await _cashFlowProvider.removeEntry(_entry.id);
      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
        ),
        title: Text(
          'Cash Flow Details',
          style: GoogleFonts.poppins(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: NammaBackground(showWatermark: true)),
          SafeArea(
            child: FutureBuilder<ShoppingListModel?>(
              future: _shoppingListRepository.fetchListById(_entry.shoppingListId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                final shoppingList = snapshot.data;
                final items = shoppingList?.items ?? const <String>[];

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Image.asset(
                              'lib/images/last.jpeg',
                              width: 78,
                              height: 78,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Namma Stock',
                              style: GoogleFonts.poppins(color: AppColors.primaryDark, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          shoppingList?.title ?? _entry.shoppingListName,
                          style: GoogleFonts.poppins(color: AppColors.text, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Shopping List',
                        style: GoogleFonts.poppins(color: AppColors.text, fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: items.isEmpty
                              ? Center(
                                  child: Text(
                                    'No shopping items available.',
                                    style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 13.5),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: items.length,
                                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    return Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: AppColors.leaf,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${index + 1}',
                                            style: GoogleFonts.poppins(color: AppColors.primaryDark, fontSize: 12, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            items[index],
                                            style: GoogleFonts.poppins(color: AppColors.text, fontSize: 14, height: 1.4),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Amount Spent',
                        style: GoogleFonts.poppins(color: AppColors.text, fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.leaf,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          '₹${_entry.amount.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(color: AppColors.primaryDark, fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _editAmount,
                              icon: const Icon(Icons.edit_note_rounded),
                              label: Text('Edit Amount', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryDark,
                                side: const BorderSide(color: AppColors.primary),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _deleteEntry,
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: Text('Delete', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primaryDark,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
