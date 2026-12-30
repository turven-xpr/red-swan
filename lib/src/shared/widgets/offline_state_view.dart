import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../core/theme/design_system.dart';

/// Unified offline / unreachable empty-state widget styled with [DS] tokens.
///
/// Shown across the app whenever a user accesses a feature that requires an
/// internet connection (or hasn't been downloaded for offline use yet).
class OfflineStateView extends StatelessWidget {
  const OfflineStateView({
    super.key,
    this.title = 'You are offline',
    this.message =
        'Connect to the internet to load this content, or open items you downloaded for offline use.',
    this.retryLabel = 'Try again',
    this.onRetry,
    this.compact = false,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: DS.s16, vertical: DS.s8),
        padding: const EdgeInsets.symmetric(horizontal: DS.s12, vertical: DS.s12),
        decoration: BoxDecoration(
          color: DS.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(DS.rMd),
          border: Border.all(
            color: DS.primary.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              LucideIcons.wifiOff,
              size: 18,
              color: DS.primary,
            ),
            const SizedBox(width: DS.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: DS.caption(
                      context,
                      color: DS.textPrimary(context),
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DS.caption(context).copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(width: DS.s8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: DS.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DS.s8,
                    vertical: DS.s4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onRetry,
                child: Text(
                  retryLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DS.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: DS.surfaceMuted(context),
                shape: BoxShape.circle,
                border: Border.all(color: DS.border(context), width: 1),
              ),
              child: Icon(
                LucideIcons.wifiOff,
                size: 28,
                color: DS.textSecondary(context),
              ),
            ),
            const SizedBox(height: DS.s16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: DS.subheading(context).copyWith(fontSize: 17),
            ),
            const SizedBox(height: DS.s8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: DS.caption(context).copyWith(fontSize: 13.5, height: 1.4),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: DS.s16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: DS.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DS.s16,
                    vertical: DS.s12 - 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DS.rMd),
                  ),
                ),
                onPressed: onRetry,
                icon: const Icon(LucideIcons.refreshCw, size: 15),
                label: Text(
                  retryLabel,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
