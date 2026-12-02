import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Gray placeholder in the shape of a MovieCard, shown while its page loads.
/// It fades in and out so it reads as "loading", not as an empty card.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key});

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    lowerBound: 0.4,
  )..repeat(reverse: true);

  @override
  void dispose() {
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
