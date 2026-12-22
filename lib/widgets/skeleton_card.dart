// ─── כרטיס טעינה ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// צורה אפורה בגודל של כרטיס, שמוצגת עד שהעמוד מגיע.
/// היא מתבהרת ומתכהה, כדי שיהיה ברור שזו טעינה ולא כרטיס ריק.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key});

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  // הלוך וחזור בלי הפסקה, בין שקיפות חלקית למלאה.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    lowerBound: 0.4,
  )..repeat(reverse: true);

  @override
  void dispose() {
    // עוצרים את האנימציה כשהכרטיס יורד מהמסך.
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _pulse,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _box(double.infinity, null)),
          const SizedBox(height: AppSpacing.sm),
          _box(120, AppSizes.textSmall),
          const SizedBox(height: AppSpacing.xs),
          _box(40, AppSizes.textSmall),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }

  Widget _box(double width, double? height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(AppRadius.poster),
    ),
  );
}
