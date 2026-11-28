import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/movie_poster_card.dart';
import '../../shared/widgets/section_header.dart';
import 'movie_detail_screen.dart';

/// Màn hình Danh sách phim yêu thích (Watchlist).
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({
    super.key,
    required this.onAskAiAboutMovie,
    required this.onExploreMovies,
  });

  final void Function(String prompt) onAskAiAboutMovie;
  final VoidCallback onExploreMovies;

  void _openDetail(BuildContext context, MovieModel movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MovieDetailScreen(
          movie: movie,
          onAskAiAboutMovie: (selected) {
            onAskAiAboutMovie(
              'Tóm tắt đánh giá và lịch chiếu của phim ${selected.title}.',
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final savedMovies = controller.watchlistMovies;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        children: [
          SectionHeader(
            title: 'Phim yêu thích (${savedMovies.length})',
            subtitle: 'Danh sách phim bạn đã đánh dấu muốn xem',
          ),
          const SizedBox(height: 16),
          if (savedMovies.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.bookmark_add_outlined,
                      size: 48,
                      color: AppTokens.primarySoft,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Danh sách Watchlist của bạn đang trống.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Hãy nhấn biểu tượng đánh dấu trên thẻ phim để lưu lại và nhận gợi ý từ CineMate.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: onExploreMovies,
                      icon: const Icon(Icons.explore_rounded),
                      label: const Text('Khám phá phim ngay'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...savedMovies.map(
              (movie) => Padding(
                key: ValueKey('watchlist_movie_${movie.id}'),
                padding: const EdgeInsets.only(bottom: 12),
                child: MoviePosterCard(
                  movie: movie,
                  isSaved: true,
                  onTap: () => _openDetail(context, movie),
                  onToggleWatchlist: () => controller.toggleWatchlist(movie.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
