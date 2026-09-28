import 'package:flutter/material.dart';

import '../../constants/app_sizes.dart';
import '../../data/supabase_table_watch.dart';
import 'app_loading_indicator.dart';

/// Standard "something went wrong" state with an optional retry action.
///
/// The friendly [message] stays visible. Technical [detail] (the raw
/// exception) sits in a compact gray card, collapsed until opened.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.detail,
    this.onRetry,
  });

  final String message;
  final String? detail;
  final VoidCallback? onRetry;

  /// Realtime subscribe timeouts are not real load failures — keep showing
  /// the spinner until data arrives (or a genuine error does).
  static Widget fromWatch({
    required Object error,
    required String message,
    VoidCallback? onRetry,
  }) {
    if (isTransientRealtimeError(error)) {
      return const AppLoadingIndicator();
    }
    return AppErrorView(
      message: message,
      detail: '$error',
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final hasDetail = detail != null && detail!.trim().isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 20,
                color: muted.withValues(alpha: 0.55),
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              if (hasDetail) ...[
                const SizedBox(height: AppSizes.sm),
                _ErrorDetailCard(detail: detail!.trim()),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: AppSizes.xs),
                TextButton.icon(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: muted.withValues(alpha: 0.8),
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: theme.textTheme.labelSmall,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.sm,
                      vertical: AppSizes.xs,
                    ),
                  ),
                  icon: const Icon(Icons.refresh, size: 14),
                  label: const Text('Tentar novamente'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Lets long URLs wrap at separators instead of overflowing the card.
String _softBreak(String value) {
  return value.replaceAllMapped(
    RegExp(r'([/?&=])'),
    (match) => '${match[1]}\u200b',
  );
}

class _ErrorDetailCard extends StatefulWidget {
  const _ErrorDetailCard({required this.detail});

  final String detail;

  @override
  State<_ErrorDetailCard> createState() => _ErrorDetailCardState();
}

class _ErrorDetailCardState extends State<_ErrorDetailCard> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Material(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm + AppSizes.xs,
            vertical: AppSizes.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ver detalhes',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: muted.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 16,
                    color: muted.withValues(alpha: 0.55),
                  ),
                ],
              ),
              if (_expanded) ...[
                const SizedBox(height: AppSizes.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 96),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      _softBreak(widget.detail),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: muted.withValues(alpha: 0.65),
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
