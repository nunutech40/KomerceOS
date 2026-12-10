import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/features/superapp/features/home/widgets/home_skeleton.dart';

class KendalaFilterShimmer extends StatelessWidget {
  const KendalaFilterShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShimmerBox(width: 96, height: 16, borderRadius: 6),
        const SizedBox(height: AppSpacing.sm),
        const _FilterFieldShimmer(),
        const SizedBox(height: AppSpacing.md3),
        const _FilterFieldShimmer(),
        const SizedBox(height: AppSpacing.md3),
        const _FilterFieldShimmer(),
        const SizedBox(height: AppSpacing.md),
        const ShimmerBox(width: 64, height: 16, borderRadius: 6),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: const [
            Expanded(child: _FilterFieldShimmer()),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: _FilterFieldShimmer()),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

class _FilterFieldShimmer extends StatelessWidget {
  const _FilterFieldShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        ShimmerBox(width: 72, height: 11, borderRadius: 4),
        SizedBox(height: AppSpacing.xs),
        ShimmerBox(width: double.infinity, height: 46, borderRadius: 10),
      ],
    );
  }
}

