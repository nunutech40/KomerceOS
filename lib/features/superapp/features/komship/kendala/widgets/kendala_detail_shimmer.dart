import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/features/superapp/features/home/widgets/home_skeleton.dart';

class KendalaDetailShimmer extends StatelessWidget {
  const KendalaDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderColorEAEA),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  children: [
                    ShimmerBox(width: 150, height: 18, borderRadius: 6),
                    Spacer(),
                    ShimmerBox(width: 96, height: 24, borderRadius: 100),
                  ],
                ),
                SizedBox(height: AppSpacing.xs),
                ShimmerBox(width: 120, height: 12, borderRadius: 6),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderColorEAEA),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerBox(width: 130, height: 16, borderRadius: 6),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 140),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 110),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 90),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 130),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 160),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 140),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 180),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderColorEAEA),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBox(width: 110, height: 16, borderRadius: 6),
                ShimmerBox(width: 96, height: 18, borderRadius: 6),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderColorEAEA),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBox(width: 140, height: 16, borderRadius: 6),
                    ShimmerBox(width: 56, height: 22, borderRadius: 6),
                  ],
                ),
                SizedBox(height: AppSpacing.md3),
                _DetailRowShimmer(valueWidth: 40),
                SizedBox(height: AppSpacing.sm),
                _DetailRowShimmer(valueWidth: 50),
                SizedBox(height: AppSpacing.md),
                _TimelineStepShimmer(),
                SizedBox(height: AppSpacing.md),
                _TimelineStepShimmer(),
                SizedBox(height: AppSpacing.md),
                _TimelineStepShimmer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRowShimmer extends StatelessWidget {
  const _DetailRowShimmer({required this.valueWidth});

  final double valueWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 112,
          child: Align(
            alignment: Alignment.centerLeft,
            child: ShimmerBox(width: 78, height: 12, borderRadius: 6),
          ),
        ),
        ShimmerBox(width: valueWidth, height: 12, borderRadius: 6),
      ],
    );
  }
}

class _TimelineStepShimmer extends StatelessWidget {
  const _TimelineStepShimmer();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: ShimmerBox(width: 10, height: 10, borderRadius: 5),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ShimmerBox(width: 180, height: 13, borderRadius: 6),
              SizedBox(height: 6),
              ShimmerBox(width: 130, height: 11, borderRadius: 6),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const ShimmerBox(width: 74, height: 11, borderRadius: 6),
      ],
    );
  }
}

