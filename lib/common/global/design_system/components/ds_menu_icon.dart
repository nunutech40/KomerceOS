import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/app_colors.dart';
import 'package:komtim_partner/common/global/design_system/app_typography.dart';

class DsMenuIcon extends StatelessWidget {
  final Widget icon;
  final String title;
  final VoidCallback? onTap;
  final Color? textColor;
  final int? badgeCount;

  const DsMenuIcon({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
    this.textColor,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    final count = badgeCount;
    final showBadge = count != null && count > 0;
    final badgeLabel = showBadge ? (count > 99 ? '99+' : '$count') : '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: icon,
                    ),
                  ),
                  if (showBadge)
                    Positioned(
                      top: -8,
                      right: -10,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBase,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          badgeLabel,
                          style: AppTypography.bodyMdMedium.copyWith(
                            color: AppColors.alwaysWhite,
                            fontSize: 10,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMdMedium.copyWith(
                  color: textColor ?? AppColors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}