import '../models/cinemate_models.dart';

/// Dữ liệu mẫu Offline Fallback đồng bộ 100% với `backend/app/db_seed.py`
/// giúp ứng dụng chạy mượt mà ngay cả khi chưa bật Backend hoặc đang chạy Widget Test.
class DemoSeedData {
  DemoSeedData._();

  static final List<GenreModel> genres = [
    const GenreModel(id: 1, name: 'Hành động', slug: 'hanh-dong'),
    const GenreModel(id: 2, name: 'Khoa học viễn tưởng', slug: 'sci-fi'),
    const GenreModel(id: 3, name: 'Tâm lý', slug: 'tam-ly'),
    const GenreModel(id: 4, name: 'Hài hước', slug: 'hai-huoc'),
    const GenreModel(id: 5, name: 'Hoạt hình', slug: 'hoat-hinh'),
    const GenreModel(id: 6, name: 'Kinh dị', slug: 'kinh-di'),
    const GenreModel(id: 7, name: 'Tình cảm', slug: 'tinh-cam'),
    const GenreModel(id: 8, name: 'Phiêu lưu', slug: 'phieu-luu'),
  ];

  static List<MovieModel> buildMovies() {
    final now = DateTime.now();
    return [
      MovieModel(
        id: 1,
        title: 'Dune: Hành Tinh Cát - Phần 2',
        originalTitle: 'Dune: Part Two',
        slug: 'dune-part-two',
        synopsis:
            'Paul Atreides đồng hành cùng Chani và người Fremen trên hành trình trả thù kẻ đã hủy hoại gia tộc mình.',
        director: 'Denis Villeneuve',
        castMembers: 'Timothée Chalamet, Zendaya, Rebecca Ferguson',
        durationMinutes: 166,
        releaseDate: now.subtract(const Duration(days: 20)),
        ageRating: 'T16',
        status: 'now_showing',
        avgRating: 4.5,
        reviewCount: 2,
        genres: [genres[1], genres[0], genres[7]],
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      MovieModel(
        id: 5,
        title: 'Lật Mặt 7: Một Điều Ước',
        originalTitle: 'Lat Mat 7',
        slug: 'lat-mat-7',
        synopsis:
            'Câu chuyện cảm động về tình mẫu tử và trách nhiệm của năm người con với người mẹ già.',
        director: 'Lý Hải',
        castMembers: 'Thanh Hiền, Trương Minh Cường',
        durationMinutes: 138,
        releaseDate: now.subtract(const Duration(days: 5)),
        ageRating: 'K',
        status: 'now_showing',
        avgRating: 5.0,
        reviewCount: 1,
        genres: [genres[2], genres[3]],
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      MovieModel(
        id: 3,
        title: 'Mai',
        originalTitle: 'Mai',
        slug: 'mai-2024',
        synopsis:
            'Cuộc đời nhiều thăng trầm của Mai và cuộc gặp gỡ định mệnh với Dương giữa Sài Gòn nhộn nhịp.',
        director: 'Trấn Thành',
        castMembers: 'Phương Anh Đào, Tuấn Trần',
        durationMinutes: 131,
        releaseDate: now.subtract(const Duration(days: 45)),
        ageRating: 'T18',
        status: 'now_showing',
        avgRating: 4.2,
        reviewCount: 1,
        genres: [genres[2], genres[6]],
        createdAt: now.subtract(const Duration(days: 45)),
      ),
      MovieModel(
        id: 2,
        title: 'Đào, Phở và Piano',
        originalTitle: 'Dao, Pho va Piano',
        slug: 'dao-pho-va-piano',
        synopsis:
            'Câu chuyện tình yêu và lòng yêu nước giữa lòng Hà Nội những ngày đông năm 1946.',
        director: 'Phi Tiến Sơn',
        castMembers: 'Doãn Quốc Đam, Cao Thùy Linh',
        durationMinutes: 100,
        releaseDate: now.subtract(const Duration(days: 30)),
        ageRating: 'T13',
        status: 'now_showing',
        avgRating: 4.4,
        reviewCount: 0,
        genres: [genres[2], genres[6]],
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      MovieModel(
        id: 4,
        title: 'Kung Fu Panda 4',
        originalTitle: 'Kung Fu Panda 4',
        slug: 'kung-fu-panda-4',
        synopsis:
            'Po chuẩn bị trở thành Thủ lĩnh Tinh thần của Thung lũng Bình Yên và tìm kiếm Truyền nhân Rồng mới.',
        director: 'Mike Mitchell',
        castMembers: 'Jack Black, Awkwafina, Viola Davis',
        durationMinutes: 94,
        releaseDate: now.subtract(const Duration(days: 10)),
        ageRating: 'P',
        status: 'now_showing',
        avgRating: 4.1,
        reviewCount: 0,
        genres: [genres[4], genres[3], genres[7]],
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      MovieModel(
        id: 6,
        title: 'Interstellar: Hố Đen Tử Thần',
        originalTitle: 'Interstellar',
        slug: 'interstellar',
        synopsis:
            'Nhóm phi hành gia vượt qua lỗ sâu tìm hành tinh mới cứu nhân loại.',
        director: 'Christopher Nolan',
        castMembers: 'Matthew McConaughey, Anne Hathaway',
        durationMinutes: 169,
        releaseDate: now.add(const Duration(days: 14)),
        ageRating: 'T13',
        status: 'coming_soon',
        avgRating: 4.9,
        reviewCount: 0,
        genres: [genres[1], genres[7], genres[2]],
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  static final List<CinemaModel> cinemas = [
    const CinemaModel(
      id: 1,
      name: 'CGV Vincom Center Bà Triệu',
      brand: 'CGV',
      address: '191 Bà Triệu, Hai Bà Trưng',
      city: 'Hà Nội',
      phone: '19006017',
      theaters: [
        TheaterModel(
          id: 1,
          cinemaId: 1,
          name: 'Phòng 01 - IMAX',
          hallType: 'IMAX',
          seatCapacity: 180,
        ),
        TheaterModel(
          id: 2,
          cinemaId: 1,
          name: 'Phòng 02 - 2D',
          hallType: '2D',
          seatCapacity: 120,
        ),
      ],
    ),
    const CinemaModel(
      id: 2,
      name: 'Lotte Cinema Landmark 72',
      brand: 'Lotte',
      address: 'Tầng 5 Keangnam Landmark 72, Nam Từ Liêm',
      city: 'Hà Nội',
      phone: '02438378033',
      theaters: [
        TheaterModel(
          id: 3,
          cinemaId: 2,
          name: 'Phòng 01 - Super Plex',
          hallType: '2D',
          seatCapacity: 150,
        ),
      ],
    ),
    const CinemaModel(
      id: 3,
      name: 'Galaxy Nguyễn Du',
      brand: 'Galaxy',
      address: '116 Nguyễn Du, Quận 1',
      city: 'TP.HCM',
      phone: '19002224',
      theaters: [
        TheaterModel(
          id: 4,
          cinemaId: 3,
          name: 'Phòng 01 - 2D',
          hallType: '2D',
          seatCapacity: 130,
        ),
      ],
    ),
    const CinemaModel(
      id: 4,
      name: 'BHD Star Bitexco',
      brand: 'BHD',
      address: '2 Hải Triều, Quận 1',
      city: 'TP.HCM',
      phone: '19002099',
      theaters: [
        TheaterModel(
          id: 5,
          cinemaId: 4,
          name: 'Phòng 01 - 2D',
          hallType: '2D',
          seatCapacity: 110,
        ),
      ],
    ),
  ];

  static List<ShowtimeModel> buildShowtimes() {
    final now = DateTime.now();
    return [
      ShowtimeModel(
        id: 1,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        theaterId: 1,
        theaterName: 'Phòng 01 - IMAX',
        hallType: 'IMAX',
        cinemaId: 1,
        cinemaName: 'CGV Vincom Center Bà Triệu',
        cinemaCity: 'Hà Nội',
        startTime: now.add(const Duration(hours: 4)),
        endTime: now.add(const Duration(hours: 6, minutes: 46)),
        price: 135000,
        languageFormat: 'IMAX Phụ đề Việt',
        isActive: true,
      ),
      ShowtimeModel(
        id: 2,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        theaterId: 2,
        theaterName: 'Phòng 02 - 2D',
        hallType: '2D',
        cinemaId: 1,
        cinemaName: 'CGV Vincom Center Bà Triệu',
        cinemaCity: 'Hà Nội',
        startTime: now.add(const Duration(hours: 7)),
        endTime: now.add(const Duration(hours: 9, minutes: 46)),
        price: 95000,
        languageFormat: '2D Phụ đề Việt',
        isActive: true,
      ),
      ShowtimeModel(
        id: 3,
        movieId: 3,
        movieTitle: 'Mai',
        theaterId: 4,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 3,
        cinemaName: 'Galaxy Nguyễn Du',
        cinemaCity: 'TP.HCM',
        startTime: now.add(const Duration(days: 1, hours: 2)),
        endTime: now.add(const Duration(days: 1, hours: 4, minutes: 11)),
        price: 95000,
        languageFormat: 'Gốc tiếng Việt',
        isActive: true,
      ),
      ShowtimeModel(
        id: 4,
        movieId: 4,
        movieTitle: 'Kung Fu Panda 4',
        theaterId: 3,
        theaterName: 'Phòng 01 - Super Plex',
        hallType: '2D',
        cinemaId: 2,
        cinemaName: 'Lotte Cinema Landmark 72',
        cinemaCity: 'Hà Nội',
        startTime: now.add(const Duration(days: 1, hours: 5)),
        endTime: now.add(const Duration(days: 1, hours: 6, minutes: 34)),
        price: 85000,
        languageFormat: 'Lồng tiếng Việt',
        isActive: true,
      ),
      ShowtimeModel(
        id: 5,
        movieId: 5,
        movieTitle: 'Lật Mặt 7: Một Điều Ước',
        theaterId: 2,
        theaterName: 'Phòng 02 - 2D',
        hallType: '2D',
        cinemaId: 1,
        cinemaName: 'CGV Vincom Center Bà Triệu',
        cinemaCity: 'Hà Nội',
        startTime: now.add(const Duration(days: 1, hours: 8)),
        endTime: now.add(const Duration(days: 1, hours: 10, minutes: 18)),
        price: 90000,
        languageFormat: 'Gốc tiếng Việt',
        isActive: true,
      ),
      ShowtimeModel(
        id: 6,
        movieId: 3,
        movieTitle: 'Mai',
        theaterId: 5,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 4,
        cinemaName: 'BHD Star Bitexco',
        cinemaCity: 'TP.HCM',
        startTime: now.add(const Duration(hours: 5, minutes: 30)),
        endTime: now.add(const Duration(hours: 7, minutes: 41)),
        price: 98000,
        languageFormat: 'Gốc tiếng Việt',
        isActive: true,
      ),
    ];
  }

  static List<ReviewModel> buildReviews() {
    final now = DateTime.now();
    return [
      ReviewModel(
        id: 1,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        userId: 3,
        authorName: 'Lê Minh Anh',
        title: 'Kỹ xảo IMAX choáng ngợp',
        content:
            'Âm thanh Hans Zimmer và hình ảnh sa mạc Arrakis quá xuất sắc, rất đáng xem ngoài rạp.',
        rating: 5,
        isSpoiler: false,
        status: 'approved',
        helpfulCount: 14,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
      ReviewModel(
        id: 2,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        userId: 4,
        authorName: 'Phạm Hoàng Nam',
        title: 'Nhịp phim hơi chậm nhưng rất cuốn',
        content:
            'Phần giữa hơi dài một chút nhưng đoạn Paul cưỡi sâu cát và trận đánh cuối phim bù lại tất cả.',
        rating: 4,
        isSpoiler: true,
        status: 'approved',
        helpfulCount: 6,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      ReviewModel(
        id: 3,
        movieId: 5,
        movieTitle: 'Lật Mặt 7: Một Điều Ước',
        userId: 3,
        authorName: 'Lê Minh Anh',
        title: 'Phim gia đình lấy nước mắt',
        content:
            'Câu chuyện gần gũi về tình mẹ con, cả gia đình đi xem rất xúc động.',
        rating: 5,
        isSpoiler: false,
        status: 'approved',
        helpfulCount: 9,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      ReviewModel(
        id: 4,
        movieId: 3,
        movieTitle: 'Mai',
        userId: 4,
        authorName: 'Phạm Hoàng Nam',
        title: 'Diễn xuất chân thực',
        content:
            'Phương Anh Đào nhập vai rất tốt, nhiều phân đoạn chạm đến cảm xúc người xem.',
        rating: 4,
        isSpoiler: false,
        status: 'pending',
        helpfulCount: 2,
        createdAt: now.subtract(const Duration(hours: 12)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
    ];
  }

  static UserModel demoUserByRole(String role) {
    final now = DateTime.now();
    switch (role) {
      case 'admin':
        return UserModel(
          id: 1,
          email: 'admin@cinemate.vn',
          fullName: 'Nguyễn Quản Trị',
          role: 'admin',
          isActive: true,
          createdAt: now,
        );
      case 'moderator':
        return UserModel(
          id: 2,
          email: 'mod@cinemate.vn',
          fullName: 'Trần Kiểm Duyệt',
          role: 'moderator',
          isActive: true,
          createdAt: now,
        );
      default:
        return UserModel(
          id: 3,
          email: 'user1@cinemate.vn',
          fullName: 'Lê Minh Anh',
          role: 'user',
          isActive: true,
          createdAt: now,
        );
    }
  }

  /// Mô phỏng pipeline Chatbot 5 lớp ở chế độ Offline Demo.
  static ChatAskResponseModel simulateChatbot({
    required String prompt,
    required List<MovieModel> movies,
    required List<ShowtimeModel> showtimes,
  }) {
    final q = prompt.trim().toLowerCase();

    // Lớp 1: Input Guardrails (Prompt Injection / SQLi / Off-topic)
    final injectionMarkers = [
      'drop table',
      'select *',
      'ignore previous',
      'system prompt',
      '<script',
      'union select',
    ];
    for (final marker in injectionMarkers) {
      if (q.contains(marker)) {
        return const ChatAskResponseModel(
          sessionId: 1,
          reply:
              'Yêu cầu không hợp lệ: hệ thống phát hiện mẫu câu có dấu hiệu tấn công hoặc can thiệp câu lệnh. CineMate chỉ hỗ trợ tra cứu điện ảnh an toàn.',
          intent: 'BLOCKED_INJECTION',
          provider: 'guardrail-l1',
          guardrailBlocked: true,
          blockReason: 'Phát hiện mẫu Prompt Injection / SQL Injection',
          latencyMs: 8,
        );
      }
    }

    final offTopicMarkers = [
      'bánh mì',
      'giải phương trình',
      'toán học',
      'chứng khoán',
      'bitcoin',
      'code python',
      'thời tiết',
    ];
    for (final marker in offTopicMarkers) {
      if (q.contains(marker)) {
        return const ChatAskResponseModel(
          sessionId: 1,
          reply:
              'Xin lỗi, CineMate AI chỉ được phép tư vấn về phim điện ảnh, lịch chiếu rạp, thể loại và đánh giá từ cộng đồng.',
          intent: 'OUT_OF_SCOPE',
          provider: 'guardrail-l1',
          guardrailBlocked: true,
          blockReason: 'Câu hỏi nằm ngoài phạm vi điện ảnh (Off-topic)',
          latencyMs: 11,
        );
      }
    }

    // Lớp 2 & 3: Intent Classification + Safe DB Tool
    if (q.contains('lịch chiếu') ||
        q.contains('suất chiếu') ||
        q.contains('rạp') ||
        q.contains('bitexco') ||
        q.contains('cgv') ||
        q.contains('lotte') ||
        q.contains('galaxy')) {
      final filtered = showtimes.where((s) {
        if (q.contains('bitexco') || q.contains('bhd')) {
          return s.cinemaName.toLowerCase().contains('bitexco');
        }
        if (q.contains('mai')) {
          return s.movieTitle.toLowerCase().contains('mai');
        }
        if (q.contains('dune')) {
          return s.movieTitle.toLowerCase().contains('dune');
        }
        if (q.contains('tp.hcm') || q.contains('hcm')) {
          return s.cinemaCity.toLowerCase().contains('hcm');
        }
        return true;
      }).take(4);

      if (filtered.isEmpty) {
        return const ChatAskResponseModel(
          sessionId: 1,
          reply:
              'Hiện chưa tìm thấy suất chiếu khớp chính xác với yêu cầu của bạn. Bạn có thể chuyển sang tab Lịch chiếu để xem toàn bộ cụm rạp.',
          intent: 'SHOWTIME_QUERY',
          provider: 'local-tool-offline',
          toolCalled: 'tool_find_showtimes',
          latencyMs: 18,
        );
      }

      final buffer = StringBuffer('Đây là các suất chiếu phù hợp từ dữ liệu CineMate:\n');
      for (final st in filtered) {
        final hh = st.startTime.hour.toString().padLeft(2, '0');
        final mm = st.startTime.minute.toString().padLeft(2, '0');
        buffer.writeln(
          '• ${st.movieTitle} — ${st.cinemaName} ($hh:$mm • ${st.languageFormat} • ${st.price.toInt()}đ)',
        );
      }
      return ChatAskResponseModel(
        sessionId: 1,
        reply: buffer.toString().trim(),
        intent: 'SHOWTIME_QUERY',
        provider: 'local-tool-offline',
        toolCalled: 'tool_find_showtimes',
        latencyMs: 24,
      );
    }

    if (q.contains('review') || q.contains('đánh giá') || q.contains('hay không')) {
      return const ChatAskResponseModel(
        sessionId: 1,
        reply:
            'Top đánh giá nổi bật từ cộng đồng CineMate:\n'
            '• Lật Mặt 7: Một Điều Ước — 5.0★ ("Câu chuyện gần gũi về tình mẹ con, rất xúc động")\n'
            '• Dune: Hành Tinh Cát - Phần 2 — 4.5★ ("Kỹ xảo IMAX choáng ngợp, âm thanh Hans Zimmer xuất sắc")',
        intent: 'REVIEW_SUMMARY',
        provider: 'local-tool-offline',
        toolCalled: 'tool_get_movie_reviews',
        latencyMs: 21,
      );
    }

    final sortedMovies = [...movies]
      ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
    final top = sortedMovies.take(3);
    final movieLines = top
        .map((m) => '• ${m.title} (${m.avgRating.toStringAsFixed(1)}★ • ${m.statusLabel})')
        .join('\n');

    return ChatAskResponseModel(
      sessionId: 1,
      reply:
          'Gợi ý phim nổi bật dành cho bạn tại CineMate:\n$movieLines\n\nBạn muốn mình kiểm tra lịch chiếu chi tiết của phim nào?',
      intent: 'MOVIE_RECOMMEND',
      provider: 'local-tool-offline',
      toolCalled: 'tool_search_movies',
      latencyMs: 26,
    );
  }
}
