import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/features/superapp/features/home/widgets/home_skeleton.dart';

class KendalaSummaryShimmer extends StatelessWidget {
  const KendalaSummaryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md3),
      decoration: BoxDecoration(
        color: AppColors.alwaysWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderColorEAEA),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ShimmerBox(width: 32, height: 32, borderRadius: 16),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  ShimmerBox(width: 110, height: 14, borderRadius: 6),
                  SizedBox(height: 6),
                  ShimmerBox(width: 72, height: 12, borderRadius: 6),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md3),
          Row(
            children: const [
              Expanded(child: _SummaryTileShimmer()),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: _SummaryTileShimmer()),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: const [
              Expanded(child: _SummaryTileShimmer()),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: _SummaryTileShimmer()),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryTileShimmer extends StatelessWidget {
  const _SummaryTileShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerBox(width: 84, height: 12, borderRadius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: 40, height: 16, borderRadius: 6),
        ],
      ),
    );
  }
}

class KendalaListHeaderShimmer extends StatelessWidget {
  const KendalaListHeaderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: ShimmerBox(width: 150, height: 18, borderRadius: 6),
          ),
        ),
        ShimmerBox(width: 104, height: 24, borderRadius: 100),
      ],
    );
  }
}

class KendalaTicketListShimmer extends StatelessWidget {
  const KendalaTicketListShimmer({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        itemCount,
        (index) => Padding(
          padding: EdgeInsets.only(
            bottom: index == itemCount - 1 ? 0 : AppSpacing.md3,
          ),
          child: const _KendalaTicketCardShimmer(),
        ),
      ),
    );
  }
}

class _KendalaTicketCardShimmer extends StatelessWidget {
  const _KendalaTicketCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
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
              ShimmerBox(width: 120, height: 16, borderRadius: 6),
              Spacer(),
              ShimmerBox(width: 88, height: 24, borderRadius: 100),
            ],
          ),
          SizedBox(height: AppSpacing.md3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 80, height: 12, borderRadius: 6),
              ShimmerBox(width: 120, height: 12, borderRadius: 6),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 96, height: 12, borderRadius: 6),
              ShimmerBox(width: 110, height: 12, borderRadius: 6),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 72, height: 12, borderRadius: 6),
              ShimmerBox(width: 130, height: 12, borderRadius: 6),
            ],
          ),
          SizedBox(height: AppSpacing.md3),
          ShimmerBox(width: double.infinity, height: 38, borderRadius: 10),
        ],
      ),
    );
  }
}

