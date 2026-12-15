import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import '../movies/movie_detail_screen.dart';

/// Màn hình đọc chi tiết bài viết Tin tức / Đánh giá / Khuyến mãi điện ảnh.
class ArticleDetailScreen extends StatefulWidget {
  const ArticleDetailScreen({
    super.key,
    required this.article,
    required this.onAskAiAboutMovie,
  });

  final ArticleModel article;
  final void Function(String prompt) onAskAiAboutMovie;

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _bumpedView = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_bumpedView) {
      _bumpedView = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          CineMateScope.of(context).incrementArticleView(widget.article.id);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final article = controller.articles
            .where((a) => a.id == widget.article.id)
            .firstOrNull ??
        widget.article;
    final linkedMovie = article.movieId == null
        ? null
        : controller.filteredMovies
            .cast<MovieModel?>()
            .firstWhere((m) => m?.id == article.movieId, orElse: () => null);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(article.categoryLabel)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTokens.card,
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      article.categoryLabel.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    article.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 15,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          article.authorName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.visibility_outlined,
                        size: 15,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${article.viewCount} lượt đọc',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              article.summary,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              article.content,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
            const SizedBox(height: 16),
            Text(
              'Xuất bản: ${CineFormatters.formatDateShort(article.publishedAt)}',
              style: theme.textTheme.bodySmall,
            ),
            if (linkedMovie != null) ...[
              const SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTokens.primary,
                    child: Icon(Icons.movie_rounded, color: Colors.white),
                  ),
                  title: Text(
                    linkedMovie.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${linkedMovie.satisfactionPercent}% hài lòng • Xem lịch chiếu & đặt vé',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MovieDetailScreen(
                          movie: linkedMovie,
                          onAskAiAboutMovie: (m) => widget.onAskAiAboutMovie(
                            'Phim ${m.title} có suất chiếu nào sắp tới?',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
