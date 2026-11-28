import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';

/// Hàng đợi kiểm duyệt đánh giá dành riêng cho Moderator / Admin (RBAC).
class ModerationQueueSheet extends StatelessWidget {
  const ModerationQueueSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final reviews = controller.moderationQueueReviews;

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      color: AppTokens.aiViolet,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kiểm duyệt Review (${reviews.length})',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTarget,
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: reviews.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      return _ModerationCard(
                        key: ValueKey('mod_review_${review.id}'),
                        review: review,
                        onApprove: () => controller.moderateReview(
                          review: review,
                          status: 'approved',
                          note: 'Đã duyệt qua Mobile Moderator',
                        ),
                        onReject: () => controller.moderateReview(
                          review: review,
                          status: 'rejected',
                          note: 'Từ chối do không phù hợp quy chuẩn cộng đồng',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ModerationCard extends StatelessWidget {
  const _ModerationCard({
    super.key,
    required this.review,
    required this.onApprove,
    required this.onReject,
  });

  final ReviewModel review;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = switch (review.status) {
      'approved' => AppTokens.success,
      'rejected' => AppTokens.danger,
      _ => AppTokens.gold,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${review.movieTitle} • ${review.authorName}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppTokens.aiCyan,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    review.status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${review.title} (${review.rating}★)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(review.content, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.block_rounded, size: 18),
                    label: const Text('Từ chối'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: const Text('Duyệt bài'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
