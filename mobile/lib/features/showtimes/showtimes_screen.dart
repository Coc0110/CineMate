import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import '../booking/seat_selection_screen.dart';
import '../movies/movie_detail_screen.dart';

/// Màn hình Lịch chiếu chuẩn Moveek / CGV:
/// Thanh lịch 7 ngày dọc + lọc thành phố/chuỗi rạp + gom suất chiếu theo từng Cụm rạp & lưới giờ chiếu gọn.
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

  static const _brands = [
    'Tất cả',
    'CGV',
    'Lotte',
    'Galaxy',
    'BHD',
    'Beta',
    'Cinestar',
  ];

  String _dayTopLabel(int offset, DateTime date) {
    if (offset == 0) return 'Hôm nay';
    const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return weekdays[date.weekday - 1];
  }

  bool _isSameDay(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const cities = ['Tất cả', 'TP.HCM', 'Hà Nội'];
    final today = DateTime.now();
    final dayOptions = List<DateTime>.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day).add(Duration(days: i)),
    );

    final cinemas = controller.cinemas.where((c) {
      if (controller.selectedCity != 'Tất cả' &&
          !c.city.toLowerCase().contains(controller.selectedCity.toLowerCase())) {
        return false;
      }
      if (controller.selectedBrand != 'Tất cả' &&
          c.brand.toLowerCase() != controller.selectedBrand.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();

    final showtimes = controller.filteredShowtimes.where((s) {
      if (_selectedCinemaId != null && s.cinemaId != _selectedCinemaId) {
        return false;
      }
      return true;
    }).toList();

    // Gom nhóm suất chiếu theo Cụm rạp (cinemaId) -> Phim (movieId)
    final Map<int, List<ShowtimeModel>> byCinema = {};
    for (final st in showtimes) {
      byCinema.putIfAbsent(st.cinemaId, () => []).add(st);
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => controller.refreshFromBackend(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              'Lịch chiếu & Cụm rạp',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),

            // Thanh lịch 7 ngày kiểu Moveek
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: dayOptions.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final selected = controller.selectedDate == null;
                    return _DateTile(
                      key: const ValueKey('showtime_date_all'),
                      topLabel: 'Tất cả',
                      mainLabel: '7N',
                      selected: selected,
                      onTap: () => controller.setSelectedDate(null),
                    );
                  }
                  final offset = index - 1;
                  final d = dayOptions[offset];
                  return _DateTile(
                    key: ValueKey('showtime_date_$offset'),
                    topLabel: _dayTopLabel(offset, d),
                    mainLabel: '${d.day}',
                    selected: _isSameDay(controller.selectedDate, d),
                    onTap: () => controller.setSelectedDate(d),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Thành phố & Chuỗi rạp gọn
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...cities.map((city) {
                    final selected = controller.selectedCity == city;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        key: ValueKey('city_chip_$city'),
                        label: Text(city),
                        selected: selected,
                        onSelected: (_) {
                          controller.setSelectedCity(city);
                          setState(() => _selectedCinemaId = null);
                        },
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  ..._brands.where((b) => b != 'Tất cả').map((brand) {
                    final selected = controller.selectedBrand == brand;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        key: ValueKey('brand_chip_$brand'),
                        label: Text(brand),
                        selected: selected,
                        onSelected: (_) {
                          controller.setSelectedBrand(
                            selected ? 'Tất cả' : brand,
                          );
                          setState(() => _selectedCinemaId = null);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Dải chọn nhanh Cụm rạp
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cinemas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cinema = cinemas[index];
                  final isSelected = _selectedCinemaId == cinema.id;
                  return InkWell(
                    key: ValueKey('cinema_card_${cinema.id}'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      setState(() {
                        _selectedCinemaId = isSelected ? null : cinema.id;
                      });
                    },
                    child: Container(
                      width: 196,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTokens.primary.withValues(alpha: 0.14)
                            : theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? AppTokens.primary
                              : theme.colorScheme.outline,
                          width: isSelected ? 1.4 : 0.8,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            cinema.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${cinema.brand} • ${cinema.city}',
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
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Danh sách suất chiếu gom theo từng Cụm rạp & lưới giờ chiếu
            if (byCinema.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Không có suất chiếu phù hợp với bộ lọc hiện tại.'),
                ),
              )
            else
              ...byCinema.entries.map((entry) {
                final cinemaSlots = entry.value;
                final firstSlot = cinemaSlots.first;
                final cinemaInfo = controller.cinemas
                    .where((c) => c.id == entry.key)
                    .firstOrNull;

                // Gom theo phim trong rạp
                final Map<int, List<ShowtimeModel>> byMovie = {};
                for (final s in cinemaSlots) {
                  byMovie.putIfAbsent(s.movieId, () => []).add(s);
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTokens.primary,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                cinemaInfo?.brand ?? 'RẠP',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                firstSlot.cinemaName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (cinemaInfo != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            cinemaInfo.address,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppTokens.textSecondaryDark
                                  : AppTokens.textSecondaryLight,
                            ),
                          ),
                        ],
                        const Divider(height: 20),

                        ...byMovie.entries.map((mEntry) {
                          final movieSlots = mEntry.value;
                          final movieObj = controller.filteredMovies
                              .cast<MovieModel?>()
                              .firstWhere(
                                (m) => m?.id == mEntry.key,
                                orElse: () => null,
                              );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: movieObj == null
                                      ? null
                                      : () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => MovieDetailScreen(
                                                movie: movieObj,
                                                onAskAiAboutMovie: (selected) {
                                                  widget.onAskAiWithPrompt(
                                                    'Cho tôi lịch chiếu phim ${selected.title}.',
                                                  );
                                                },
                                              ),
                                            ),
                                          );
                                        },
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          movieSlots.first.movieTitle,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      if (movieObj != null)
                                        Text(
                                          '${movieObj.durationMinutes}p • ${movieObj.ageRating}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: isDark
                                                ? AppTokens.textSecondaryDark
                                                : AppTokens.textSecondaryLight,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: movieSlots.map((st) {
                                    return InkWell(
                                      key: ValueKey('showtime_row_${st.id}'),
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
                                        width: 98,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppTokens.surfaceAlt
                                              : AppTokens.surfaceAltLight,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: theme.colorScheme.outline,
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              CineFormatters.formatTime(
                                                st.startTime,
                                              ),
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
                                                    ? AppTokens
                                                        .textSecondaryDark
                                                    : AppTokens
                                                        .textSecondaryLight,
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
                          );
                        }),
                      ],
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

class _DateTile extends StatelessWidget {
  const _DateTile({
    super.key,
    required this.topLabel,
    required this.mainLabel,
    required this.selected,
    required this.onTap,
  });

  final String topLabel;
  final String mainLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 58,
        decoration: BoxDecoration(
          color: selected ? AppTokens.primary : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppTokens.primary : theme.colorScheme.outline,
            width: 0.8,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              topLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppTokens.textSecondaryDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              mainLabel,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: selected ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
