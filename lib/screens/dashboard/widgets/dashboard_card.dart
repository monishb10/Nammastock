import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/animations/app_animation_system.dart';
import '../../../core/constants/app_colors.dart';
import '../models/dashboard_item.dart';

class DashboardCard extends StatefulWidget {
  const DashboardCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final DashboardItem item;
  final VoidCallback onTap;

  @override
  State<DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<DashboardCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final isMyBillsCard = widget.item.title == 'My Bills';

    final cardContent = AnimatedScale(
      scale: _scale,
      duration: AppAnimationDurations.micro,
      curve: AppAnimationCurves.ease,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5EA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                widget.item.icon,
                color: AppColors.primaryDark,
                size: 24,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.item.title,
              style: GoogleFonts.poppins(
                color: AppColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.item.subtitle,
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: AppColors.mutedText,
                fontSize: 12.5,
                height: 1.38,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );

    final card = GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.98),
      onTapUp: (_) => setState(() => _scale = 1),
      onTapCancel: () => setState(() => _scale = 1),
      onTap: widget.onTap,
      child: isMyBillsCard
          ? AspectRatio(
              aspectRatio: 1,
              child: cardContent,
            )
          : cardContent,
    );

    return card;
  }
}
