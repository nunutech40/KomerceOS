import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:url_launcher/url_launcher.dart';

class KendalaRejectionReasonSheet extends StatefulWidget {
  const KendalaRejectionReasonSheet({
    super.key,
    required this.reason,
    this.evidenceUrl,
    this.onEvidenceTap,
  });

  final String reason;
  final String? evidenceUrl;
  final VoidCallback? onEvidenceTap;

  static Future<void> show(
    BuildContext context, {
    required String reason,
    String? evidenceUrl,
    VoidCallback? onEvidenceTap,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => KendalaRejectionReasonSheet(
        reason: reason,
        evidenceUrl: evidenceUrl,
        onEvidenceTap: onEvidenceTap,
      ),
    );
  }

  @override
  State<KendalaRejectionReasonSheet> createState() =>
      _KendalaRejectionReasonSheetState();
}

class _KendalaRejectionReasonSheetState
    extends State<KendalaRejectionReasonSheet> {
  static final RegExp _urlRegex = RegExp(
    r'https?:\/\/[^\s<>"\)\]]+',
    caseSensitive: false,
  );

  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  List<InlineSpan> _buildReasonSpans(
    String text,
    TextStyle baseStyle,
    TextStyle linkStyle,
  ) {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();

    final spans = <InlineSpan>[];
    var currentIndex = 0;

    for (final match in _urlRegex.allMatches(text)) {
      if (match.start > currentIndex) {
        spans.add(
          TextSpan(
            text: text.substring(currentIndex, match.start),
            style: baseStyle,
          ),
        );
      }

      var url = match.group(0) ?? '';
      var trailing = '';
      while (url.isNotEmpty && '.,;:!?'.contains(url[url.length - 1])) {
        trailing = url[url.length - 1] + trailing;
        url = url.substring(0, url.length - 1);
      }

      if (url.isNotEmpty) {
        final recognizer = TapGestureRecognizer()
          ..onTap = () => _openUrl(url);
        _recognizers.add(recognizer);
        spans.add(
          TextSpan(
            text: url,
            style: linkStyle,
            recognizer: recognizer,
          ),
        );
      }

      if (trailing.isNotEmpty) {
        spans.add(TextSpan(text: trailing, style: baseStyle));
      }

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(currentIndex),
          style: baseStyle,
        ),
      );
    }

    if (spans.isEmpty) {
      spans.add(TextSpan(text: text, style: baseStyle));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = AppTypography.bodySmRegular.copyWith(
      color: AppColors.black,
      height: 1.5,
    );
    final linkStyle = AppTypography.bodySmMedium.copyWith(
      color: AppColors.secondaryBase,
      height: 1.5,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.secondaryBase,
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgPopup,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(30),
        ),
        border: Border.all(
          color: AppColors.alwaysWhite,
          width: 1,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 36),
              Expanded(
                child: Text(
                  'Alasan Penolakan',
                  textAlign: TextAlign.center,
                  style: AppTypography.headingXs.copyWith(
                    color: AppColors.black0A0A,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.alwaysWhite,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.grey700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: _buildReasonSpans(
                      widget.reason,
                      baseStyle,
                      linkStyle,
                    ),
                  ),
                ),
                if (widget.evidenceUrl != null &&
                    widget.evidenceUrl!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  GestureDetector(
                    onTap: widget.onEvidenceTap ??
                        () => _openUrl(widget.evidenceUrl!),
                    child: Text(
                      widget.evidenceUrl!,
                      style: AppTypography.bodySmMedium.copyWith(
                        color: AppColors.secondaryBase,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.secondaryBase,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DsButton(
            text: 'Kembali',
            height: 44,
            borderRadius: AppRadius.md,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

