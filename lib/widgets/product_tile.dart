import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_colors.dart';
import '../models/product.dart';
import 'custom_checkbox.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.onToggle,
    required this.onDelete,
    this.showDelete = true,
    this.onEdit,
    this.onReorder,
  });

  final Product product;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final bool showDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onReorder;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onToggle,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CustomCheckbox(value: product.isSelected, onChanged: (_) => onToggle()),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                product.name,
                style: GoogleFonts.poppins(
                  color: AppColors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (onEdit != null)
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: AppColors.primaryDark),
              ),
            if (showDelete)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.primaryDark),
              ),
            if (onReorder != null)
              IconButton(
                onPressed: onReorder,
                icon: const Icon(Icons.drag_handle_rounded, color: AppColors.primaryDark),
              ),
          ],
        ),
      ),
    );
  }
}
