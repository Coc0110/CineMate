import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import '../../shared/widgets/movie_poster_card.dart';
import '../../shared/widgets/section_header.dart';
import 'movie_detail_screen.dart';

/// Màn hình Khám phá phim: Spotlight Hero, Full-Text Search, lọc thể loại & danh sách phim.
class MoviesHomeScreen extends StatefulWidget {
  const MoviesHomeScreen({
    super.key,
    required this.onNavigateToChatbot,
    required this.onNavigateToShowtimes,
  });

  final void Function(String? prefilledPrompt) onNavigateToChatbot;
  final VoidCallback onNavigateToShowtimes;

  @override
  State<MoviesHomeScreen> createState() => _MoviesHomeScreenState();
}

class _MoviesHomeScreenState extends State<MoviesHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(BuildContext context, MovieModel movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MovieDetailScreen(
          movie: movie,
          onAskAiAboutMovie: (selected) {
            widget.onNavigateToChatbot(
              'Phim ${selected.title} có lịch chiếu và đánh giá như thế nào?',
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final featured = controller.featuredMovie;
    final movies = controller.filteredMovies;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => controller.refreshFromBackend(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.spaceMd,
            AppTokens.spaceSm,
            AppTokens.spaceMd,
            AppTokens.spaceLg,
          ),
          children: [
            // Top Status Bar
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTokens.primary, AppTokens.aiViolet],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_movies_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CineMate',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: controller.isBackendOnline
                                  ? AppTokens.success
                                  : AppTokens.gold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            controller.isBackendOnline
                                ? 'Live FastAPI PostgreSQL'
                                : 'Offline Demo Mode',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Đồng bộ từ Backend',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: controller.isLoading
                      ? null
                      : () => controller.refreshFromBackend(),
                  icon: controller.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded),
                ),
                IconButton(
                  tooltip: controller.isDarkMode
                      ? 'Chuyển sang giao diện Sáng'
                      : 'Chuyển sang OLED Dark',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: controller.toggleThemeMode,
                  icon: Icon(
                    controller.isDarkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Search Input
            TextField(
              controller: _searchController,
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Tìm tên phim, đạo diễn, nội dung...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: controller.searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Xóa tìm kiếm',
                        constraints: const BoxConstraints(
                          minWidth: AppTokens.minTouchTarget,
                          minHeight: AppTokens.minTouchTarget,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          controller.setSearchQuery('');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            // Featured Hero Banner
            if (featured != null &&
                controller.searchQuery.isEmpty &&
                controller.selectedGenreSlug == null) ...[
              _FeaturedHeroBanner(
                movie: featured,
                onTapDetail: () => _openDetail(context, featured),
                onTapShowtimes: widget.onNavigateToShowtimes,
              ),
              const SizedBox(height: 20),
            ],

            // Status & Sort Filter Row
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipItem(
                          label: 'Tất cả',
                          selected: controller.selectedMovieStatus == null,
                          onSelected: () => controller.selectMovieStatus(null),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipItem(
                          label: 'Đang chiếu',
                          selected:
                              controller.selectedMovieStatus == 'now_showing',
                          onSelected: () =>
                              controller.selectMovieStatus('now_showing'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipItem(
                          label: 'Sắp chiếu',
                          selected:
                              controller.selectedMovieStatus == 'coming_soon',
                          onSelected: () =>
                              controller.selectMovieStatus('coming_soon'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.sortBy,
                    borderRadius: BorderRadius.circular(12),
                    items: const [
                      DropdownMenuItem(value: 'rating', child: Text('Điểm cao')),
                      DropdownMenuItem(value: 'latest', child: Text('Mới nhất')),
                      DropdownMenuItem(value: 'title', child: Text('Tên A-Z')),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.setSortBy(v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Genre Horizontal Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: controller.genres.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final genre = controller.genres[index];
                  final selected = controller.selectedGenreSlug == genre.slug;
                  return FilterChip(
                    key: ValueKey('genre_${genre.slug}'),
                    label: Text(genre.name),
                    selected: selected,
                    onSelected: (_) => controller.selectGenre(genre.slug),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            SectionHeader(
              title: 'Danh sách phim (${movies.length})',
              subtitle: 'Chạm vào phim để xem lịch chiếu & đánh giá chi tiết',
              trailingLabel: 'Hỏi AI',
              onTrailingTap: () => widget.onNavigateToChatbot(null),
            ),
            const SizedBox(height: 12),

            if (movies.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.movie_filter_outlined, size: 42),
                      const SizedBox(height: 10),
                      const Text(
                        'Không tìm thấy phim khớp với bộ lọc hiện tại.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          controller.setSearchQuery('');
                          controller.selectGenre(null);
                          controller.selectMovieStatus(null);
                        },
                        child: const Text('Đặt lại bộ lọc'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...movies.map(
                (movie) => Padding(
                  key: ValueKey('movie_item_${movie.id}'),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: MoviePosterCard(
                    movie: movie,
                    isSaved: controller.isInWatchlist(movie.id),
                    onTap: () => _openDetail(context, movie),
                    onToggleWatchlist: () =>
                        controller.toggleWatchlist(movie.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedHeroBanner extends StatelessWidget {
  const _FeaturedHeroBanner({
    required this.movie,
    required this.onTapDetail,
    required this.onTapShowtimes,
  });

  final MovieModel movie;
  final VoidCallback onTapDetail;
  final VoidCallback onTapShowtimes;

  @override
  Widget build(BuildContext context) {
    final palette = CineFormatters.posterPalette(movie.slug);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.first, palette[1], AppTokens.surface],
        ),
        border: Border.all(
          color: AppTokens.primarySoft.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 15,
                      color: AppTokens.gold,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Nổi bật hôm nay',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppTokens.gold, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      movie.avgRating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            movie.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${movie.director} • ${movie.durationMinutes} phút • ${movie.ageRating}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            movie.synopsis,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onTapDetail,
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: const Text('Xem chi tiết'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onTapShowtimes,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                  icon: const Icon(Icons.schedule_rounded),
                  label: const Text('Lịch chiếu'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
