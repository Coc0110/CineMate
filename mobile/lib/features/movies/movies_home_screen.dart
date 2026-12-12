import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/movie_poster_card.dart';
import '../booking/my_tickets_screen.dart';
import '../news/article_detail_screen.dart';
import 'movie_detail_screen.dart';

/// Trang chủ Khám phá phim theo phong cách Cinema Tối thương mại (CGV / Netflix / Moveek Dark).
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
  bool _showSearchBar = false;
  bool _isRankingMode = false;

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

  void _openArticle(BuildContext context, ArticleModel article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailScreen(
          article: article,
          onAskAiAboutMovie: widget.onNavigateToChatbot,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final featured = controller.featuredMovie;
    final movies = [...controller.filteredMovies];
    if (_isRankingMode) {
      movies
        ..removeWhere((m) => !m.hasRating)
        ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => controller.refreshFromBackend(),
        child: CustomScrollView(
          slivers: [
            // Header thương hiệu tối giản (không hiển thị trạng thái kỹ thuật)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppTokens.primary,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'CineMate',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Tìm kiếm phim',
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTarget,
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      onPressed: () {
                        setState(() {
                          _showSearchBar = !_showSearchBar;
                          if (!_showSearchBar &&
                              controller.searchQuery.isNotEmpty) {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          }
                        });
                      },
                      icon: Icon(
                        _showSearchBar
                            ? Icons.close_rounded
                            : Icons.search_rounded,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('header_my_tickets_btn'),
                      tooltip: 'Vé của tôi',
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTarget,
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const MyTicketsScreen(),
                          ),
                        );
                      },
                      icon: Badge(
                        isLabelVisible: controller.confirmedBookingsCount > 0,
                        backgroundColor: AppTokens.primary,
                        label: Text('${controller.confirmedBookingsCount}'),
                        child: const Icon(Icons.confirmation_number_outlined),
                      ),
                    ),
                    IconButton(
                      tooltip: controller.isDarkMode
                          ? 'Chế độ Sáng'
                          : 'Chế độ Rạp Tối',
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTarget,
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      onPressed: controller.toggleThemeMode,
                      icon: Icon(
                        controller.isDarkMode
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_showSearchBar)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: controller.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Tìm tên phim, đạo diễn...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: controller.searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                controller.setSearchQuery('');
                              },
                              icon: const Icon(Icons.clear_rounded, size: 18),
                            )
                          : null,
                    ),
                  ),
                ),
              ),

            // Full-bleed Cinematic Hero Banner
            if (featured != null &&
                controller.searchQuery.isEmpty &&
                controller.selectedGenreSlug == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CinematicHeroBanner(
                    movie: featured,
                    bgColor: theme.scaffoldBackgroundColor,
                    onTapBuy: () => _openDetail(context, featured),
                    onTapShowtimes: widget.onNavigateToShowtimes,
                  ),
                ),
              ),

            // Thanh Tab gạch chân gọn kiểu Moveek / Netflix
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    _UnderlineTab(
                      label: 'Tất cả',
                      selected: !_isRankingMode &&
                          controller.selectedMovieStatus == null,
                      onTap: () {
                        setState(() => _isRankingMode = false);
                        controller.selectMovieStatus(null);
                      },
                    ),
                    _UnderlineTab(
                      label: 'Đang chiếu',
                      selected: !_isRankingMode &&
                          controller.selectedMovieStatus == 'now_showing',
                      onTap: () {
                        setState(() => _isRankingMode = false);
                        controller.selectMovieStatus('now_showing');
                      },
                    ),
                    _UnderlineTab(
                      label: 'Sắp chiếu',
                      selected: !_isRankingMode &&
                          controller.selectedMovieStatus == 'coming_soon',
                      onTap: () {
                        setState(() => _isRankingMode = false);
                        controller.selectMovieStatus('coming_soon');
                      },
                    ),
                    _UnderlineTab(
                      label: 'BXH',
                      selected: _isRankingMode,
                      onTap: () {
                        setState(() => _isRankingMode = !_isRankingMode);
                        controller.selectMovieStatus(null);
                        controller.setSortBy('rating');
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Dải thể loại tối giản
            SliverToBoxAdapter(
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.genres.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final genre = controller.genres[index];
                    final selected =
                        controller.selectedGenreSlug == genre.slug;
                    return GestureDetector(
                      key: ValueKey('genre_${genre.slug}'),
                      onTap: () => controller.selectGenre(genre.slug),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTokens.primary
                              : (isDark
                                  ? AppTokens.surfaceAlt
                                  : AppTokens.surfaceAltLight),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          genre.name,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? Colors.white
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Lưới Poster 2 cột chuẩn rạp
            if (movies.isEmpty && controller.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Đang tải danh sách phim từ máy chủ...'),
                    ],
                  ),
                ),
              )
            else if (movies.isEmpty &&
                !controller.isBackendOnline &&
                controller.searchQuery.isEmpty &&
                controller.selectedGenreSlug == null &&
                controller.selectedMovieStatus == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 42),
                      const SizedBox(height: 10),
                      const Text(
                        'Chưa kết nối được máy chủ dữ liệu CineMate. Hãy bật Docker + FastAPI Backend rồi nhấn Thử lại.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => controller.refreshFromBackend(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              )
            else if (movies.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.movie_filter_outlined, size: 40),
                      const SizedBox(height: 8),
                      const Text('Không tìm thấy phim phù hợp.'),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          controller.setSearchQuery('');
                          controller.selectGenre(null);
                          controller.selectMovieStatus(null);
                        },
                        child: const Text('Xem tất cả phim'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.56,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 18,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final movie = movies[index];
                      return KeyedSubtree(
                        key: ValueKey('movie_item_${movie.id}'),
                        child: MovieGridPosterCard(
                          movie: movie,
                          isSaved: controller.isInWatchlist(movie.id),
                          rankNumber: _isRankingMode ? index + 1 : null,
                          onTap: () => _openDetail(context, movie),
                          onToggleWatchlist: () =>
                              controller.toggleWatchlist(movie.id),
                        ),
                      );
                    },
                    childCount: movies.length,
                  ),
                ),
              ),

            // Tin tức & Ưu đãi tối giản cuối trang
            if (controller.articles.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 26, 0, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Tin điện ảnh & Ưu đãi',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 128,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.articles.take(5).length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final article = controller.articles[index];
                            return SizedBox(
                              width: 240,
                              child: Card(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    AppTokens.radiusMd,
                                  ),
                                  onTap: () => _openArticle(context, article),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          article.categoryLabel,
                                          style: const TextStyle(
                                            color: AppTokens.primary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          article.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            height: 1.25,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          article.authorName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: AppTokens.textSecondaryDark,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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

class _CinematicHeroBanner extends StatelessWidget {
  const _CinematicHeroBanner({
    required this.movie,
    required this.bgColor,
    required this.onTapBuy,
    required this.onTapShowtimes,
  });

  final MovieModel movie;
  final Color bgColor;
  final VoidCallback onTapBuy;
  final VoidCallback onTapShowtimes;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 340,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          MoviePosterArtwork(movie: movie, borderRadius: 0),
          // Scrim mượt tan vào nền #0B0B0D
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.45, 0.85, 1.0],
                colors: [
                  bgColor.withValues(alpha: 0.25),
                  Colors.transparent,
                  bgColor.withValues(alpha: 0.88),
                  bgColor,
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTokens.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        movie.ageRating,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (movie.hasRating) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: AppTokens.gold,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${movie.avgRating.toStringAsFixed(1)} (${movie.satisfactionPercent}%)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${movie.director} • ${movie.durationMinutes} phút',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onTapBuy,
                        icon: const Icon(
                          Icons.confirmation_number_rounded,
                          size: 18,
                        ),
                        label: const Text('Mua vé'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onTapShowtimes,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.48),
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.36),
                          ),
                        ),
                        child: const Text('Lịch chiếu'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnderlineTab extends StatelessWidget {
  const _UnderlineTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.only(right: 18, top: 6, bottom: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 2.5,
              width: selected ? 26 : 0,
              decoration: BoxDecoration(
                color: AppTokens.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
