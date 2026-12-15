import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import '../../shared/widgets/movie_poster_card.dart';
import '../../shared/widgets/section_header.dart';
import '../booking/seat_selection_screen.dart';
import '../reviews/review_form_sheet.dart';

/// Màn hình Chi tiết phim: Metadata điện ảnh, Watchlist, Tab Lịch chiếu & Tab Đánh giá.
class MovieDetailScreen extends StatefulWidget {
  const MovieDetailScreen({
    super.key,
    required this.movie,
    required this.onAskAiAboutMovie,
  });

  final MovieModel movie;
  final void Function(MovieModel movie) onAskAiAboutMovie;

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final Set<int> _revealedSpoilers = <int>{};
  int _activeSubTab = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    CineMateScope.of(context).fetchMovieReviews(widget.movie.id);
  }

  void _openTrailerSheet(MovieModel movie) {
    final url = movie.trailerUrl;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trailer chính thức • ${movie.title}',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTokens.aiViolet.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTokens.aiViolet.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.play_circle_filled_rounded,
                      color: AppTokens.primarySoft,
                      size: 34,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        (url != null && url.isNotEmpty)
                            ? url
                            : 'Chưa có đường dẫn YouTube Trailer từ TMDB cho phim này.',
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (url != null && url.isNotEmpty)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: url));
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã sao chép link Trailer YouTube!'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Sao chép link Trailer'),
                      ),
                    )
                  else
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Đóng'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openReviewSheet() async {
    if (widget.movie.isComingSoon) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Phim chưa khởi chiếu, bạn có thể lưu vào danh sách Muốn xem trước!',
          ),
        ),
      );
      return;
    }
    final controller = CineMateScope.of(context);
    if (controller.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hãy đăng nhập ở tab Tài khoản (hoặc dùng Đăng nhập nhanh Demo) để viết đánh giá.',
          ),
        ),
      );
      return;
    }

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReviewFormSheet(
        movieId: widget.movie.id,
        movieTitle: widget.movie.title,
      ),
    );
    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã đăng bài đánh giá thành công!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final movie = controller.filteredMovies
        .cast<MovieModel?>()
        .firstWhere(
          (m) => m?.id == widget.movie.id,
          orElse: () => widget.movie,
        )!;
    final theme = Theme.of(context);
    final bgColor = theme.scaffoldBackgroundColor;
    final isSaved = controller.isInWatchlist(movie.id);
    final showtimes = controller.showtimesForMovie(movie.id);
    final reviews = controller.reviewsForMovie(
      movie.id,
      includePending: controller.currentUser?.isModeratorOrAdmin ?? false,
    );

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              actions: [
                IconButton(
                  tooltip: isSaved ? 'Bỏ Watchlist' : 'Thêm Watchlist',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: () => controller.toggleWatchlist(movie.id),
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isSaved ? AppTokens.primary : Colors.white,
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    MoviePosterArtwork(movie: movie, borderRadius: 0),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.5, 1.0],
                          colors: [
                            bgColor.withValues(alpha: 0.35),
                            Colors.transparent,
                            bgColor,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 56, 16, 54),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTokens.primary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  movie.ageRating,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (movie.hasRating) ...[
                                      const Icon(
                                        Icons.star_rounded,
                                        color: AppTokens.gold,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${movie.avgRating.toStringAsFixed(1)} • ${movie.satisfactionPercent}% hài lòng (${movie.reviewCount})',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ] else
                                      Text(
                                        movie.isComingSoon
                                            ? (movie.releaseDate != null
                                                ? 'Khởi chiếu ${CineFormatters.formatDateShort(movie.releaseDate!)}'
                                                : 'Sắp chiếu')
                                            : 'Mới ra rạp',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                  ],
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
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaChip(
                          icon: Icons.schedule_rounded,
                          label: '${movie.durationMinutes} phút',
                        ),
                        _MetaChip(
                          icon: Icons.local_movies_rounded,
                          label: movie.statusLabel,
                        ),
                        if (movie.releaseDate != null)
                          _MetaChip(
                            icon: Icons.calendar_today_rounded,
                            label: CineFormatters.formatDateShort(
                              movie.releaseDate!,
                            ),
                          ),
                        ...movie.genres.map(
                          (g) => Chip(label: Text(g.name)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Đạo diễn: ${movie.director}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Diễn viên: ${movie.castMembers}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      movie.synopsis,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openTrailerSheet(movie),
                            icon: const Icon(Icons.play_circle_outline_rounded),
                            label: const Text('Trailer'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onAskAiAboutMovie(movie);
                            },
                            icon: const Icon(Icons.auto_awesome_rounded),
                            label: const Text('Hỏi AI'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _openReviewSheet,
                            icon: const Icon(Icons.rate_review_rounded),
                            label: const Text('Đánh giá'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SegmentedButton<int>(
                      segments: [
                        ButtonSegment<int>(
                          value: 0,
                          icon: const Icon(Icons.theaters_rounded),
                          label: Text('Lịch chiếu (${showtimes.length})'),
                        ),
                        ButtonSegment<int>(
                          value: 1,
                          icon: const Icon(Icons.reviews_rounded),
                          label: Text('Đánh giá (${reviews.length})'),
                        ),
                      ],
                      selected: {_activeSubTab},
                      onSelectionChanged: (values) {
                        setState(() => _activeSubTab = values.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_activeSubTab == 0)
                      _MovieShowtimesSection(showtimes: showtimes)
                    else
                      _ReviewsList(
                        reviews: reviews,
                        revealedSpoilers: _revealedSpoilers,
                        onRevealSpoiler: (id) =>
                            setState(() => _revealedSpoilers.add(id)),
                        onVoteHelpful: (review) async {
                          final msg = await controller.voteReviewHelpful(review);
                          if (msg != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(msg)),
                            );
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppTokens.primarySoft),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _MovieShowtimesSection extends StatefulWidget {
  const _MovieShowtimesSection({required this.showtimes});

  final List<ShowtimeModel> showtimes;

  @override
  State<_MovieShowtimesSection> createState() => _MovieShowtimesSectionState();
}

class _MovieShowtimesSectionState extends State<_MovieShowtimesSection> {
  String _cityFilter = 'Tất cả';
  int? _dayOffsetFilter;

  String _dayChipLabel(int offset, DateTime date) {
    if (offset == 0) return 'Hôm nay';
    if (offset == 1) return 'Ngày mai';
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.showtimes.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.event_busy_rounded, color: AppTokens.gold),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hiện chưa có suất chiếu mở bán cho phim này. Vui lòng theo dõi thêm.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final now = DateTime.now();
    final todayBase = DateTime(now.year, now.month, now.day);
    final filtered = widget.showtimes.where((st) {
      if (_cityFilter != 'Tất cả' &&
          !st.cinemaCity.toLowerCase().contains(_cityFilter.toLowerCase())) {
        return false;
      }
      if (_dayOffsetFilter != null) {
        final target = todayBase.add(Duration(days: _dayOffsetFilter!));
        final local = st.startTime.toLocal();
        if (local.year != target.year ||
            local.month != target.month ||
            local.day != target.day) {
          return false;
        }
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Suất chiếu tại các cụm rạp',
          subtitle: 'Chạm vào suất chiếu để chọn ghế & đặt vé ngay',
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: ['Tất cả', 'TP.HCM', 'Hà Nội'].map((city) {
            return ChoiceChip(
              label: Text(city),
              selected: _cityFilter == city,
              onSelected: (_) => setState(() => _cityFilter = city),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 8,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return ChoiceChip(
                  label: const Text('Tất cả ngày'),
                  selected: _dayOffsetFilter == null,
                  onSelected: (_) => setState(() => _dayOffsetFilter = null),
                );
              }
              final offset = index - 1;
              final d = todayBase.add(Duration(days: offset));
              return ChoiceChip(
                label: Text(_dayChipLabel(offset, d)),
                selected: _dayOffsetFilter == offset,
                onSelected: (_) => setState(() => _dayOffsetFilter = offset),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Không có suất chiếu trong khu vực/ngày đã chọn.'),
            ),
          )
        else
          ...() {
            final Map<String, List<ShowtimeModel>> grouped = {};
            for (final st in filtered) {
              grouped.putIfAbsent(st.cinemaName, () => []).add(st);
            }
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return grouped.entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          Text(
                            entry.value.first.cinemaCity,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark
                                  ? AppTokens.textSecondaryDark
                                  : AppTokens.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: entry.value.map((st) {
                          return InkWell(
                            key: ValueKey('detail_st_${st.id}'),
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      SeatSelectionScreen(showtime: st),
                                ),
                              );
                            },
                            child: Container(
                              width: 102,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTokens.surfaceAlt
                                    : AppTokens.surfaceAltLight,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outline,
                                  width: 0.8,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    CineFormatters.formatTime(st.startTime),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${st.hallType} • ${(st.price / 1000).round()}k',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? AppTokens.textSecondaryDark
                                          : AppTokens.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            });
          }(),
      ],
    );
  }
}

class _ReviewsList extends StatelessWidget {
  const _ReviewsList({
    required this.reviews,
    required this.revealedSpoilers,
    required this.onRevealSpoiler,
    required this.onVoteHelpful,
  });

  final List<ReviewModel> reviews;
  final Set<int> revealedSpoilers;
  final void Function(int reviewId) onRevealSpoiler;
  final void Function(ReviewModel review) onVoteHelpful;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Chưa có bài đánh giá nào. Hãy là người đầu tiên nhận xét!'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Đánh giá từ cộng đồng',
          subtitle: 'Bấm Hữu ích để đẩy bài đánh giá chất lượng lên đầu',
        ),
        const SizedBox(height: 12),
        ...reviews.map((review) {
          final isHiddenSpoiler =
              review.isSpoiler && !revealedSpoilers.contains(review.id);
          return Padding(
            key: ValueKey('review_card_${review.id}'),
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              AppTokens.aiViolet.withValues(alpha: 0.25),
                          child: Text(
                            review.authorName.isNotEmpty
                                ? review.authorName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTokens.aiViolet,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                review.authorName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                CineFormatters.formatDateShort(review.createdAt),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTokens.gold.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: AppTokens.gold,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${review.rating}/5',
                                style: const TextStyle(
                                  color: AppTokens.gold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      review.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (isHiddenSpoiler)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTokens.danger.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppTokens.danger.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.visibility_off_rounded,
                              color: AppTokens.danger,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text('Bài viết có tiết lộ cốt truyện.'),
                            ),
                            TextButton(
                              onPressed: () => onRevealSpoiler(review.id),
                              child: const Text('Xem ngay'),
                            ),
                          ],
                        ),
                      )
                    else
                      Text(
                        review.content,
                        style: const TextStyle(height: 1.4),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (review.status != 'approved')
                          Chip(
                            label: Text(review.status.toUpperCase()),
                          ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => onVoteHelpful(review),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              AppTokens.minTouchTarget,
                              AppTokens.minTouchTarget,
                            ),
                          ),
                          icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
                          label: Text('Hữu ích (${review.helpfulCount})'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
