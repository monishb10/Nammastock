import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../config/routes/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../models/cash_flow_model.dart';
import '../../models/shopping_list.dart';
import '../../providers/cash_flow_provider.dart';
import '../../providers/shopping_list_provider.dart';
import '../../widgets/namma_background.dart';

class CashFlowScreen extends ConsumerStatefulWidget {
  const CashFlowScreen({super.key});

  @override
  ConsumerState<CashFlowScreen> createState() => _CashFlowScreenState();
}

class _CashFlowScreenState extends ConsumerState<CashFlowScreen> {
  late final CashFlowProvider _cashFlowProvider;

  @override
  void initState() {
    super.initState();
    _cashFlowProvider = ref.read(cashFlowProvider);
  }

  Future<void> _showAmountDialog(ShoppingListModel list) async {
    final controller = TextEditingController();
    final result = await showDialog<String?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Amount Spent'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'Enter amount'),
          onChanged: (value) {
            final valid = RegExp(r'^\d*(\.\d*)?$').hasMatch(value);
            if (!valid) {
              controller.value = controller.value.copyWith(text: value.replaceAll(RegExp(r'[^\d.]'), ''));
            }
          },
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

    final entry = CashFlowModel(
      id: const Uuid().v4(),
      shoppingListId: list.id,
      shoppingListName: list.title,
      amount: amount,
      createdAt: DateTime.now(),
      imagePath: 'lib/images/ns_logo_main.png',
    );

    await _cashFlowProvider.addEntry(entry);
  }

  Future<void> _showSelectListDialog() async {
    final listsAsync = ref.read(shoppingListProvider.notifier).getLists();
    final lists = await listsAsync;

    if (!mounted || lists.isEmpty) {
      return;
    }

    final selectedList = await showDialog<ShoppingListModel?>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Select a shopping list'),
        children: lists
            .map(
              (list) => SimpleDialogOption(
                onPressed: () => Navigator.of(dialogContext).pop(list),
                child: Text(list.title),
              ),
            )
            .toList(),
      ),
    );

    if (selectedList == null) {
      return;
    }

    await _showAmountDialog(selectedList);
  }

  Future<void> _editAmount(CashFlowModel entry) async {
    final controller = TextEditingController(text: entry.amount.toString());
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

    await _cashFlowProvider.updateAmount(entry.id, amount);
  }

  Future<void> _removeEntry(CashFlowModel entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Entry'),
        content: const Text('Remove this cash flow entry?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Remove')),
        ],
      ),
    );

    if (confirmed == true) {
      await _cashFlowProvider.removeEntry(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(cashFlowProvider).watchEntries();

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
          'Cash Flow',
          style: GoogleFonts.poppins(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSelectListDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text('Add', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: NammaBackground(showWatermark: true)),
          SafeArea(
            child: StreamBuilder<List<CashFlowModel>>(
          stream: entriesAsync,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text(snapshot.error.toString()));
            }

            final entries = snapshot.data ?? [];
            if (entries.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.account_balance_wallet_rounded, size: 72, color: AppColors.primaryDark),
                      const SizedBox(height: 18),
                      Text(
                        'No cash flow entries yet.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap Add to import a shopping list and track your spend.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 13.5, height: 1.5),
                      ),
                    ],
                  ),
                ),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return InkWell(
                  onTap: () => context.push(AppRoutes.cashFlowDetails, extra: entry),
                  borderRadius: BorderRadius.circular(16),
                  child: Card(
                    color: AppColors.card,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert_rounded, color: AppColors.primary, size: 18),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editAmount(entry);
                                } else if (value == 'remove') {
                                  _removeEntry(entry);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit Amount')),
                                PopupMenuItem(value: 'remove', child: Text('Remove')),
                              ],
                            ),
                          ),
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: AppColors.background,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Image.asset(
                                      'lib/images/last.jpeg',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  entry.shoppingListName,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w700, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Amount Spent',
                            style: GoogleFonts.poppins(color: AppColors.mutedText, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${entry.amount.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(color: AppColors.primaryDark, fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
            ),
          ),
        ],
      ),
    );
  }
}
