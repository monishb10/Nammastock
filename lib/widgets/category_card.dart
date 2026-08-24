import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/animations/app_animation_system.dart';
import '../core/constants/app_colors.dart';
import '../models/category.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.onDuplicate,
    this.onShare,
  });

  final Category category;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onDuplicate;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppAnimationDurations.standard,
      curve: AppAnimationCurves.ease,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.category_rounded, color: AppColors.primaryDark),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: GoogleFonts.poppins(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${category.products.length} products',
                        style: GoogleFonts.poppins(
                          color: AppColors.mutedText,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Updated ${_formatDate(category.updatedAt)}',
                        style: GoogleFonts.poppins(
                          color: AppColors.primaryDark,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.primaryDark),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit?.call();
                        break;
                      case 'delete':
                        onDelete?.call();
                        break;
                      case 'duplicate':
                        onDuplicate?.call();
                        break;
                      case 'share':
                        onShare?.call();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit Category')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete Category')),
                    const PopupMenuItem(value: 'duplicate', child: Text('Duplicate Category')),
                    const PopupMenuItem(value: 'share', child: Text('Share Category')),
                    const PopupMenuItem(value: 'cancel', child: Text('Cancel')),
                  ],
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.primaryDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
