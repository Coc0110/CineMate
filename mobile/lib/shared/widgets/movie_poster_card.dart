import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/theme/app_tokens.dart';
import 'formatters.dart';

/// Ảnh poster dọc tỷ lệ 2:3 dùng chung cho Grid và List, có fallback sạch khi offline.
class MoviePosterArtwork extends StatelessWidget {
  const MoviePosterArtwork({
    super.key,
    required this.movie,
    this.borderRadius = 10,
  });

  final MovieModel movie;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPoster = movie.posterUrl != null && movie.posterUrl!.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        color: theme.brightness == Brightness.dark
            ? AppTokens.card
            : AppTokens.surfaceAltLight,
        child: hasPoster
            ? Image.network(
                movie.posterUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _PosterFallback(title: movie.title),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _PosterFallback(title: movie.title, loading: true);
                },
              )
            : _PosterFallback(title: movie.title),
      ),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  const _PosterFallback({required this.title, this.loading = false});

  final String title;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTokens.card,
      padding: const EdgeInsets.all(10),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_movies_outlined,
              size: 28,
              color: Colors.white.withValues(alpha: 0.28),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: loading ? 0.45 : 0.72),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thẻ Poster 2:3 tối giản chuẩn app rạp thương mại (CGV / Moveek / Netflix) cho Lưới 2 cột.
class MovieGridPosterCard extends StatelessWidget {
  const MovieGridPosterCard({
    super.key,
    required this.movie,
    required this.isSaved,
    required this.onTap,
    required this.onToggleWatchlist,
    this.rankNumber,
  });

  final MovieModel movie;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleWatchlist;
  final int? rankNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MoviePosterArtwork(movie: movie, borderRadius: 10),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.76),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      rankNumber != null ? '#$rankNumber' : movie.ageRating,
                      style: TextStyle(
                        color: rankNumber != null ? AppTokens.gold : Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.56),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onToggleWatchlist,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 17,
                          color: isSaved ? AppTokens.primary : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                if (movie.hasRating)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: AppTokens.gold,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            movie.avgRating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (movie.isComingSoon)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.80),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        movie.releaseDate != null
                            ? '${movie.releaseDate!.day.toString().padLeft(2, '0')}/${movie.releaseDate!.month.toString().padLeft(2, '0')}'
                            : 'Sắp chiếu',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            movie.isComingSoon
                ? (movie.releaseDate != null
                    ? 'Khởi chiếu ${CineFormatters.formatDateShort(movie.releaseDate!)}'
                    : 'Sắp chiếu • ${movie.durationMinutes} phút')
                : (movie.hasRating
                    ? '${movie.durationMinutes} phút • ${movie.satisfactionPercent}% hài lòng'
                    : '${movie.durationMinutes} phút • Mới ra rạp'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              color: isDark
                  ? AppTokens.textSecondaryDark
                  : AppTokens.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ phim dạng danh sách ngang tinh gọn cho Watchlist.
class MoviePosterCard extends StatelessWidget {
  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.isSaved,
    required this.onTap,
    required this.onToggleWatchlist,
  });

  final MovieModel movie;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleWatchlist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              height: 120,
              child: MoviePosterArtwork(movie: movie, borderRadius: 8),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          movie.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: isSaved
                            ? 'Xóa khỏi danh sách'
                            : 'Lưu muốn xem',
                        onPressed: onToggleWatchlist,
                        constraints: const BoxConstraints(
                          minWidth: AppTokens.minTouchTarget,
                          minHeight: AppTokens.minTouchTarget,
                        ),
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isSaved
                              ? AppTokens.primary
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${movie.director} • ${movie.durationMinutes} phút',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark
                          ? AppTokens.textSecondaryDark
                          : AppTokens.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (movie.hasRating) ...[
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppTokens.gold,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${movie.avgRating.toStringAsFixed(1)} • ${movie.satisfactionPercent}% hài lòng',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else if (movie.isComingSoon &&
                          movie.releaseDate != null) ...[
                        Text(
                          'Khởi chiếu ${CineFormatters.formatDateShort(movie.releaseDate!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        movie.statusLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: movie.status == 'now_showing'
                              ? AppTokens.success
                              : AppTokens.gold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
