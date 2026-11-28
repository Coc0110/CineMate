import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import '../../shared/widgets/section_header.dart';
import '../movies/movie_detail_screen.dart';

/// Màn hình Tra cứu lịch chiếu theo thành phố, cụm rạp và phim.
class ShowtimesScreen extends StatefulWidget {
  const ShowtimesScreen({
    super.key,
    required this.onAskAiWithPrompt,
  });

  final void Function(String prompt) onAskAiWithPrompt;

  @override
  State<ShowtimesScreen> createState() => _ShowtimesScreenState();
}

class _ShowtimesScreenState extends State<ShowtimesScreen> {
  int? _selectedCinemaId;

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final cities = ['Tất cả', 'TP.HCM', 'Hà Nội'];

    final cinemas = controller.cinemas.where((c) {
      if (controller.selectedCity == 'Tất cả') return true;
      return c.city
          .toLowerCase()
          .contains(controller.selectedCity.toLowerCase());
    }).toList();

    final showtimes = controller.filteredShowtimes.where((s) {
      if (_selectedCinemaId != null && s.cinemaId != _selectedCinemaId) {
        return false;
      }
      return true;
    }).toList();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => controller.refreshFromBackend(),
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          children: [
            const SectionHeader(
              title: 'Lịch chiếu & Cụm rạp',
              subtitle: 'Lọc nhanh theo khu vực và rạp yêu thích',
            ),
            const SizedBox(height: 12),

            // City Filter Chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: cities.map((city) {
                final selected = controller.selectedCity == city;
                return ChoiceChip(
                  key: ValueKey('city_chip_$city'),
                  label: Text(city),
                  selected: selected,
                  onSelected: (_) {
                    controller.setSelectedCity(city);
                    setState(() => _selectedCinemaId = null);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Cinema Strip
            const SectionHeader(title: 'Cụm rạp đối tác'),
            const SizedBox(height: 10),
            SizedBox(
              height: 124,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cinemas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final cinema = cinemas[index];
                  final isSelected = _selectedCinemaId == cinema.id;
                  return SizedBox(
                    width: 224,
                    child: Card(
                      key: ValueKey('cinema_card_${cinema.id}'),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                        side: BorderSide(
                          color: isSelected
                              ? AppTokens.primary
                              : theme.colorScheme.outline,
                          width: isSelected ? 1.6 : 1,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                        onTap: () {
                          setState(() {
                            _selectedCinemaId =
                                isSelected ? null : cinema.id;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTokens.primary
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      cinema.brand,
                                      style: const TextStyle(
                                        color: AppTokens.primarySoft,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    cinema.city,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                cinema.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                cinema.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                              const Spacer(),
                              Text(
                                '${cinema.theaters.length} phòng chiếu',
                                style: const TextStyle(
                                  color: AppTokens.aiCyan,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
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
            const SizedBox(height: 20),

            SectionHeader(
              title: 'Suất chiếu khả dụng (${showtimes.length})',
              trailingLabel: _selectedCinemaId != null ? 'Hiện tất cả' : null,
              onTrailingTap: _selectedCinemaId != null
                  ? () => setState(() => _selectedCinemaId = null)
                  : null,
            ),
            const SizedBox(height: 12),

            if (showtimes.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Không có suất chiếu phù hợp với bộ lọc rạp hiện tại.'),
                ),
              )
            else
              ...showtimes.map((st) {
                final movie = controller.filteredMovies.cast<MovieModel?>().firstWhere(
                      (m) => m?.id == st.movieId,
                      orElse: () => null,
                    );
                return Padding(
                  key: ValueKey('showtime_row_${st.id}'),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                      onTap: movie == null
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => MovieDetailScreen(
                                    movie: movie,
                                    onAskAiAboutMovie: (selected) {
                                      widget.onAskAiWithPrompt(
                                        'Cho tôi lịch chiếu phim ${selected.title} sắp tới.',
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 72,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color:
                                    AppTokens.aiViolet.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTokens.aiViolet
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    CineFormatters.formatTime(st.startTime),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppTokens.aiCyan,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    st.hallType,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    st.movieTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${st.cinemaName} • ${st.theaterName}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${st.languageFormat} • ${st.cinemaCity}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CineFormatters.formatVnd(st.price),
                                  style: const TextStyle(
                                    color: AppTokens.gold,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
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
    );
  }
}
