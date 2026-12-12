import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import '../../shared/widgets/section_header.dart';
import '../movies/watchlist_screen.dart';
import 'article_detail_screen.dart';

/// Tab Cộng đồng kiểu Moveek: chuyển đổi nhanh giữa Tin tức & Ưu đãi và Watchlist.
class NewsCommunityScreen extends StatefulWidget {
  const NewsCommunityScreen({
    super.key,
    required this.onAskAiAboutMovie,
    required this.onExploreMovies,
  });

  final void Function(String prompt) onAskAiAboutMovie;
  final VoidCallback onExploreMovies;

  @override
  State<NewsCommunityScreen> createState() => _NewsCommunityScreenState();
}

class _NewsCommunityScreenState extends State<NewsCommunityScreen> {
  int _mode = 0; // 0 = Tin tức & Ưu đãi, 1 = Phim muốn xem
  String _selectedCategory = 'all';

  static const _categories = [
    ('all', 'Tất cả'),
    ('news', 'Tin điện ảnh'),
    ('review', 'Đánh giá'),
    ('promo', 'Khuyến mãi'),
    ('video', 'Video'),
  ];

  void _openArticle(BuildContext context, ArticleModel article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailScreen(
          article: article,
          onAskAiAboutMovie: widget.onAskAiAboutMovie,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final watchlistCount = controller.watchlistMovies.length;

    if (_mode == 1) {
      return Column(
        children: [
          _CommunityModeSwitcher(
            selectedMode: _mode,
            watchlistCount: watchlistCount,
            onChanged: (v) => setState(() => _mode = v),
          ),
          Expanded(
            child: WatchlistScreen(
              onAskAiAboutMovie: widget.onAskAiAboutMovie,
              onExploreMovies: widget.onExploreMovies,
            ),
          ),
        ],
      );
    }

    final filteredArticles = controller.articles.where((a) {
      if (_selectedCategory == 'all') return true;
      return a.category == _selectedCategory;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          _CommunityModeSwitcher(
            selectedMode: _mode,
            watchlistCount: watchlistCount,
            onChanged: (v) => setState(() => _mode = v),
          ),
          Expanded(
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
                  const SectionHeader(
                    title: 'Tin tức & Khuyến mãi',
                    subtitle: 'Cập nhật phòng vé, bình luận phim và mã giảm giá rạp',
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        return ChoiceChip(
                          key: ValueKey('article_cat_${cat.$1}'),
                          label: Text(cat.$2),
                          selected: _selectedCategory == cat.$1,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat.$1),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (filteredArticles.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Chưa có bài viết trong chuyên mục này.'),
                      ),
                    )
                  else
                    ...filteredArticles.map((article) {
                      return Padding(
                        key: ValueKey('article_card_${article.id}'),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _openArticle(context, article),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _CategoryPill(category: article.category),
                                      const Spacer(),
                                      Icon(
                                        Icons.visibility_outlined,
                                        size: 14,
                                        color: theme.textTheme.bodySmall?.color,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${article.viewCount}',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    article.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    article.summary,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          article.authorName,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: AppTokens.textSecondaryDark,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        CineFormatters.formatDateShort(
                                          article.publishedAt,
                                        ),
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityModeSwitcher extends StatelessWidget {
  const _CommunityModeSwitcher({
    required this.selectedMode,
    required this.watchlistCount,
    required this.onChanged,
  });

  final int selectedMode;
  final int watchlistCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            segments: [
              const ButtonSegment<int>(
                value: 0,
                icon: Icon(Icons.newspaper_rounded),
                label: Text('Tin tức & Ưu đãi'),
              ),
              ButtonSegment<int>(
                value: 1,
                icon: const Icon(Icons.bookmark_rounded),
                label: Text('Muốn xem ($watchlistCount)'),
              ),
            ],
            selected: {selectedMode},
            onSelectionChanged: (v) => onChanged(v.first),
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (category) {
      'promo' => ('KHUYẾN MÃI', AppTokens.primary),
      'review' => ('ĐÁNH GIÁ', AppTokens.gold),
      'video' => ('VIDEO', AppTokens.primarySoft),
      _ => ('TIN ĐIỆN ẢNH', AppTokens.textSecondaryDark),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
