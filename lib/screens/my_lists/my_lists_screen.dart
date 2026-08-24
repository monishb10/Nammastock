import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img_pkg;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/routes/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../models/shopping_list.dart';
import '../../providers/shopping_list_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/namma_background.dart';

class MyListsScreen extends ConsumerWidget {
  const MyListsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(shoppingListProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.text,
          ),
        ),
        title: Text(
          'My Lists',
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
                if (lists.isEmpty) {
                  return EmptyState(
                    icon: Icons.list_alt_rounded,
                    title: 'No Shopping Lists Yet',
                    subtitle: 'Create a shopping list from Vendors List.',
                    buttonLabel: 'Go to Vendors List',
                    onPressed: () => context.go(AppRoutes.vendorList),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  itemCount: lists.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final list = lists[index];
                    return _ShoppingListCard(list: list);
                  },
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
}

class _ShoppingListCard extends ConsumerWidget {
  _ShoppingListCard({required this.list});

  final ShoppingListModel list;
  final GlobalKey _repaintKey = GlobalKey();

  static const List<String> _exportUnitOptions = [
    'Saram',
    'Jar',
    'Piece',
    'Packet',
    'Box',
    'Bundle',
    'Kg',
  ];

  static const List<String> _exportKgFractions = ['1/4', '1/2', '3/4'];

  Map<String, dynamic> _normalizedExportItem(int index) {
    final itemName = index < list.items.length ? list.items[index] : 'Item';
    final rawItem = index < list.itemDetails.length ? Map<String, dynamic>.from(list.itemDetails[index]) : <String, dynamic>{};
    final unit = _resolveExportUnit(rawItem);
    final quantity = _safePositiveInt(rawItem['quantity']) ?? 1;
    final wholeQuantity = _safePositiveInt(rawItem['wholeQuantity'] ?? rawItem['quantity']) ?? 1;
    final fraction = _readExportFraction(rawItem['fraction']);

    return {
      'productName': (rawItem['productName'] ?? itemName).toString(),
      'unit': unit,
      'quantity': unit == 'Kg' ? wholeQuantity : quantity,
      'wholeQuantity': unit == 'Kg' ? wholeQuantity : null,
      'fraction': unit == 'Kg' && fraction != null && fraction.isNotEmpty ? fraction : '',
    };
  }

  String _resolveExportUnit(Map<String, dynamic> item) {
    final unit = (item['unit'] ?? '').toString().trim();
    return _exportUnitOptions.contains(unit) ? unit : 'Piece';
  }

  int? _safePositiveInt(Object? value) {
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

  String? _readExportFraction(Object? value) {
    if (value is String) {
      final fraction = value.trim();
      return _exportKgFractions.contains(fraction) ? fraction : '';
    }
    return '';
  }

  String _displayExportQuantity(Map<String, dynamic> item) {
    final unit = _resolveExportUnit(item);
    if (unit != 'Kg') {
      return '${_safePositiveInt(item['quantity']) ?? 1}';
    }

    final whole = _safePositiveInt(item['wholeQuantity'] ?? item['quantity']) ?? 0;
    final fraction = _readExportFraction(item['fraction']);
    if (fraction != null && fraction.isNotEmpty) {
      return whole > 0 ? '$whole $fraction' : fraction;
    }
    return '$whole';
  }

  String _buildExportQuantityUnitText(Map<String, dynamic> item) {
    final unit = _resolveExportUnit(item);
    final quantityText = _displayExportQuantity(item);
    return 'Qty: $quantityText $unit';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RepaintBoundary(
      key: _repaintKey,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => context.push('/shopping-list/${list.id}'),
          onLongPress: () => _showDeleteDialog(context, ref),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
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
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        list.title,
                        style: GoogleFonts.poppins(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${list.totalProducts} products • ${_formatDate(list.createdAt)}',
                        style: GoogleFonts.poppins(
                          color: AppColors.mutedText,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _downloadList(context),
                  icon: const Icon(
                    Icons.download_rounded,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _downloadList(BuildContext context) async {
    const maxProductsPerImage = 50;
    const canvasWidth = 1600;
    const canvasHeight = 1200;
    final exportItems = List.generate(list.items.length, _normalizedExportItem);
    final groups = <List<Map<String, dynamic>>>[];
    for (var start = 0; start < exportItems.length; start += maxProductsPerImage) {
      final end = (start + maxProductsPerImage).clamp(0, exportItems.length);
      groups.add(exportItems.sublist(start, end));
    }
    if (groups.isEmpty) groups.add(const []);

    final logoData = await rootBundle.load('lib/images/last.jpeg');
    final footerData = await rootBundle.load('lib/images/Jerryy2.png');
    final logoCodec = await ui.instantiateImageCodec(logoData.buffer.asUint8List());
    final footerCodec = await ui.instantiateImageCodec(footerData.buffer.asUint8List());
    final logoImage = (await logoCodec.getNextFrame()).image;
    final footerImage = (await footerCodec.getNextFrame()).image;
    final temporaryDir = await getTemporaryDirectory();
    final safeName = list.title.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final files = <XFile>[];

    List<List<Map<String, dynamic>>> splitColumns(List<Map<String, dynamic>> group) {
      final firstCount = (group.length + 2) ~/ 3;
      final secondCount = (group.length - firstCount + 1) ~/ 2;
      final secondEnd = firstCount + secondCount;
      return [group.sublist(0, firstCount), group.sublist(firstCount, secondEnd), group.sublist(secondEnd)];
    }

    TextPainter painter(String text, TextStyle style, double maxWidth, {int maxLines = 1}) {
      final result = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: maxLines,
        ellipsis: '…',
      );
      result.layout(minWidth: 0, maxWidth: maxWidth);
      return result;
    }

    for (var groupIndex = 0; groupIndex < groups.length; groupIndex++) {
      final group = groups[groupIndex];
      final columns = splitColumns(group);
      final count = group.length;
      final itemFontSize = count <= 15 ? 28.0 : count <= 30 ? 23.0 : count <= 40 ? 19.0 : 16.0;
      final quantityFontSize = itemFontSize - 3;
      final rowHeight = count <= 15 ? 92.0 : count <= 30 ? 70.0 : count <= 40 ? 56.0 : 45.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, canvasWidth.toDouble(), canvasHeight.toDouble()));
      canvas.drawColor(Colors.white, BlendMode.src);

      var headerY = 42.0;
      if (groupIndex == 0) {
        const logoSize = 120.0;
        canvas.drawImageRect(
          logoImage,
          Rect.fromLTWH(0, 0, logoImage.width.toDouble(), logoImage.height.toDouble()),
          const Rect.fromLTWH((canvasWidth - logoSize) / 2, 42, logoSize, logoSize),
          Paint(),
        );
        headerY = 190.0;
      }
      final titlePainter = painter('NAMMA STOCK', GoogleFonts.poppins(color: const Color(0xFF4E7A36), fontSize: groupIndex == 0 ? 34 : 28, fontWeight: FontWeight.w700), canvasWidth.toDouble());
      titlePainter.paint(canvas, Offset((canvasWidth - titlePainter.width) / 2, headerY));
      final listTitlePainter = painter(groupIndex == 0 ? list.title : '${list.title}  Part ${groupIndex + 1}', GoogleFonts.poppins(color: const Color(0xFF222222), fontSize: groupIndex == 0 ? 28 : 23, fontWeight: FontWeight.w600), canvasWidth.toDouble());
      listTitlePainter.paint(canvas, Offset((canvasWidth - listTitlePainter.width) / 2, headerY + titlePainter.height + 10));
      final dividerY = headerY + titlePainter.height + listTitlePainter.height + 28;
      canvas.drawRect(Rect.fromLTWH(60, dividerY, canvasWidth - 120, 2), Paint()..color = const Color(0xFFE0E0E0));

      final columnWidth = (canvasWidth - 180) / 3;
      for (var columnIndex = 0; columnIndex < columns.length; columnIndex++) {
        final columnX = 60 + columnIndex * (columnWidth + 30);
        var itemY = dividerY + 32;
        final columnStartNumber = columns.take(columnIndex).fold<int>(0, (total, column) => total + column.length);
        for (var itemIndex = 0; itemIndex < columns[columnIndex].length; itemIndex++) {
          final item = columns[columnIndex][itemIndex];
          final serialNumber = columnStartNumber + itemIndex + 1;
          final namePainter = painter('$serialNumber. ${item['productName']}', GoogleFonts.poppins(color: const Color(0xFF222222), fontSize: itemFontSize, fontWeight: FontWeight.w500), columnWidth, maxLines: 2);
          namePainter.paint(canvas, Offset(columnX, itemY));
          final quantityPainter = painter(_buildExportQuantityUnitText(item), GoogleFonts.poppins(color: const Color(0xFF4E7A36), fontSize: quantityFontSize, fontWeight: FontWeight.w600), columnWidth - 20);
          quantityPainter.paint(canvas, Offset(columnX + 28, itemY + namePainter.height + 4));
          itemY += rowHeight;
        }
      }

      if (groupIndex == groups.length - 1) {
        final footerY = canvasHeight - 92.0;
        final generatedPainter = painter('Generated by', GoogleFonts.poppins(color: const Color(0xFF222222), fontSize: 16, fontWeight: FontWeight.w500), canvasWidth.toDouble());
        generatedPainter.paint(canvas, Offset((canvasWidth - generatedPainter.width) / 2, footerY - 22));
        const footerSize = 30.0;
        final footerText = painter("Jerryy's", GoogleFonts.poppins(color: const Color(0xFF4E7A36), fontSize: 18, fontWeight: FontWeight.w700), 200);
        final footerStart = (canvasWidth - footerSize - 10 - footerText.width) / 2;
        canvas.drawImageRect(footerImage, Rect.fromLTWH(0, 0, footerImage.width.toDouble(), footerImage.height.toDouble()), Rect.fromLTWH(footerStart, footerY, footerSize, footerSize), Paint());
        footerText.paint(canvas, Offset(footerStart + footerSize + 10, footerY + 4));
      }

      final uiImage = await recorder.endRecording().toImage(canvasWidth, canvasHeight);
      final pngData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
      if (pngData == null) continue;
      final decoded = img_pkg.decodePng(pngData.buffer.asUint8List());
      if (decoded == null) continue;
      final jpgBytes = img_pkg.encodeJpg(decoded, quality: 92);
      final suffix = groups.length == 1 ? '' : '_${groupIndex + 1}';
      final file = File('${temporaryDir.path}/$safeName$suffix.jpg');
      await file.writeAsBytes(jpgBytes, flush: true);
      files.add(XFile(file.path, mimeType: 'image/jpeg'));
    }

    if (files.isEmpty) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to generate image')));
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'Shopping List from Namma Stock',
          files: files,
        ),
      );
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shopping List Ready to Share')));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: $e')));
    }
  }

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Shopping List?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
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

    await ref.read(shoppingListProvider.notifier).deleteList(list.id);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Shopping List Deleted')));
    }
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
