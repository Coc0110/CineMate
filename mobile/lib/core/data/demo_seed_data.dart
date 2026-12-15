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
        posterUrl: 'https://image.tmdb.org/t/p/w500/8QdnKQyZDlN6rBSrfU1V5PctfUu.jpg',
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
        originalTitle: 'Lật Mặt 7: Một Điều Ước',
        slug: 'lat-mat-7',
        synopsis:
            'Câu chuyện cảm động về tình mẫu tử và trách nhiệm của năm người con với người mẹ già.',
        director: 'Lý Hải',
        castMembers: 'Thanh Hiền, Trương Minh Cường',
        durationMinutes: 138,
        releaseDate: now.subtract(const Duration(days: 5)),
        posterUrl: 'https://image.tmdb.org/t/p/w500/2mg6ktvWxsOG9iMBP4P1pwOYltk.jpg',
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
        posterUrl: 'https://image.tmdb.org/t/p/w500/2nF8xD200rcDawuCg5ObxxqA2fC.jpg',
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
        originalTitle: 'Đào, Phở và Piano',
        slug: 'dao-pho-va-piano',
        synopsis:
            'Câu chuyện tình yêu và lòng yêu nước giữa lòng Hà Nội những ngày đông năm 1946.',
        director: 'Phi Tiến Sơn',
        castMembers: 'Doãn Quốc Đam, Cao Thùy Linh',
        durationMinutes: 100,
        releaseDate: now.subtract(const Duration(days: 30)),
        posterUrl: 'https://image.tmdb.org/t/p/w500/jWYfucBwXG3ePh97bM5ReT1q65X.jpg',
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
        posterUrl: 'https://image.tmdb.org/t/p/w500/7quq3UOaaB0qNM7TMGMEqqghLck.jpg',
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
        posterUrl: 'https://image.tmdb.org/t/p/w500/if4TI9LbqNIrzkoOgWjX5PZYDYe.jpg',
        ageRating: 'T13',
        status: 'coming_soon',
        avgRating: 0.0,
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
          name: 'Phòng 01 - 4DX',
          hallType: '4DX',
          seatCapacity: 110,
        ),
      ],
    ),
    const CinemaModel(
      id: 5,
      name: 'Beta Cinemas Mỹ Đình',
      brand: 'Beta',
      address: 'Tầng hầm B1 Golden Palace, Nam Từ Liêm',
      city: 'Hà Nội',
      phone: '19006383',
      theaters: [
        TheaterModel(
          id: 6,
          cinemaId: 5,
          name: 'Phòng 01 - 2D',
          hallType: '2D',
          seatCapacity: 110,
        ),
      ],
    ),
    const CinemaModel(
      id: 6,
      name: 'Cinestar Quốc Thanh',
      brand: 'Cinestar',
      address: '271 Nguyễn Trãi, Quận 1',
      city: 'TP.HCM',
      phone: '02873008881',
      theaters: [
        TheaterModel(
          id: 7,
          cinemaId: 6,
          name: 'Phòng 01 - 2D',
          hallType: '2D',
          seatCapacity: 120,
        ),
      ],
    ),
  ];

  static List<ShowtimeModel> buildShowtimes() {
    final now = DateTime.now();
    final todayBase = DateTime(now.year, now.month, now.day);

    DateTime slotTime(int dayOffset, int hour, int minute) {
      final candidate = todayBase.add(Duration(days: dayOffset, hours: hour, minutes: minute));
      if (dayOffset == 0 && !candidate.isAfter(now)) {
        return now.add(Duration(hours: 1 + (hour % 4), minutes: minute));
      }
      return candidate;
    }

    ShowtimeModel st({
      required int id,
      required int movieId,
      required String movieTitle,
      required int durationMin,
      required int theaterId,
      required String theaterName,
      required String hallType,
      required int cinemaId,
      required String cinemaName,
      required String cinemaCity,
      required int dayOffset,
      required int hour,
      required int minute,
      required double price,
      required String format,
    }) {
      final start = slotTime(dayOffset, hour, minute);
      return ShowtimeModel(
        id: id,
        movieId: movieId,
        movieTitle: movieTitle,
        theaterId: theaterId,
        theaterName: theaterName,
        hallType: hallType,
        cinemaId: cinemaId,
        cinemaName: cinemaName,
        cinemaCity: cinemaCity,
        startTime: start,
        endTime: start.add(Duration(minutes: durationMin)),
        price: price,
        languageFormat: format,
        isActive: true,
      );
    }

    return [
      // Hôm nay (dayOffset = 0)
      st(
        id: 1,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        durationMin: 166,
        theaterId: 1,
        theaterName: 'Phòng 01 - IMAX',
        hallType: 'IMAX',
        cinemaId: 1,
        cinemaName: 'CGV Vincom Center Bà Triệu',
        cinemaCity: 'Hà Nội',
        dayOffset: 0,
        hour: 19,
        minute: 15,
        price: 145000,
        format: 'IMAX Phụ đề Việt',
      ),
      st(
        id: 2,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        durationMin: 166,
        theaterId: 2,
        theaterName: 'Phòng 02 - 2D',
        hallType: '2D',
        cinemaId: 1,
        cinemaName: 'CGV Vincom Center Bà Triệu',
        cinemaCity: 'Hà Nội',
        dayOffset: 0,
        hour: 21,
        minute: 0,
        price: 95000,
        format: '2D Phụ đề Việt',
      ),
      st(
        id: 3,
        movieId: 5,
        movieTitle: 'Lật Mặt 7: Một Điều Ước',
        durationMin: 138,
        theaterId: 4,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 3,
        cinemaName: 'Galaxy Nguyễn Du',
        cinemaCity: 'TP.HCM',
        dayOffset: 0,
        hour: 18,
        minute: 30,
        price: 90000,
        format: 'Gốc tiếng Việt',
      ),
      st(
        id: 4,
        movieId: 3,
        movieTitle: 'Mai',
        durationMin: 131,
        theaterId: 5,
        theaterName: 'Phòng 01 - 4DX',
        hallType: '4DX',
        cinemaId: 4,
        cinemaName: 'BHD Star Bitexco',
        cinemaCity: 'TP.HCM',
        dayOffset: 0,
        hour: 19,
        minute: 45,
        price: 125000,
        format: '4DX Gốc tiếng Việt',
      ),
      st(
        id: 5,
        movieId: 4,
        movieTitle: 'Kung Fu Panda 4',
        durationMin: 94,
        theaterId: 7,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 6,
        cinemaName: 'Cinestar Quốc Thanh',
        cinemaCity: 'TP.HCM',
        dayOffset: 0,
        hour: 17,
        minute: 30,
        price: 75000,
        format: 'Lồng tiếng Việt',
      ),
      st(
        id: 6,
        movieId: 2,
        movieTitle: 'Đào, Phở và Piano',
        durationMin: 100,
        theaterId: 6,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 5,
        cinemaName: 'Beta Cinemas Mỹ Đình',
        cinemaCity: 'Hà Nội',
        dayOffset: 0,
        hour: 20,
        minute: 0,
        price: 65000,
        format: 'Gốc tiếng Việt',
      ),
      // Ngày mai & các ngày kế tiếp (dayOffset 1..6)
      st(
        id: 7,
        movieId: 3,
        movieTitle: 'Mai',
        durationMin: 131,
        theaterId: 4,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 3,
        cinemaName: 'Galaxy Nguyễn Du',
        cinemaCity: 'TP.HCM',
        dayOffset: 1,
        hour: 14,
        minute: 15,
        price: 95000,
        format: 'Gốc tiếng Việt',
      ),
      st(
        id: 8,
        movieId: 4,
        movieTitle: 'Kung Fu Panda 4',
        durationMin: 94,
        theaterId: 3,
        theaterName: 'Phòng 01 - Super Plex',
        hallType: '2D',
        cinemaId: 2,
        cinemaName: 'Lotte Cinema Landmark 72',
        cinemaCity: 'Hà Nội',
        dayOffset: 1,
        hour: 16,
        minute: 30,
        price: 85000,
        format: 'Lồng tiếng Việt',
      ),
      st(
        id: 9,
        movieId: 5,
        movieTitle: 'Lật Mặt 7: Một Điều Ước',
        durationMin: 138,
        theaterId: 2,
        theaterName: 'Phòng 02 - 2D',
        hallType: '2D',
        cinemaId: 1,
        cinemaName: 'CGV Vincom Center Bà Triệu',
        cinemaCity: 'Hà Nội',
        dayOffset: 2,
        hour: 19,
        minute: 0,
        price: 95000,
        format: 'Gốc tiếng Việt',
      ),
      st(
        id: 10,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        durationMin: 166,
        theaterId: 5,
        theaterName: 'Phòng 01 - 4DX',
        hallType: '4DX',
        cinemaId: 4,
        cinemaName: 'BHD Star Bitexco',
        cinemaCity: 'TP.HCM',
        dayOffset: 2,
        hour: 20,
        minute: 30,
        price: 139000,
        format: '4DX Phụ đề Việt',
      ),
      st(
        id: 11,
        movieId: 5,
        movieTitle: 'Lật Mặt 7: Một Điều Ước',
        durationMin: 138,
        theaterId: 7,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 6,
        cinemaName: 'Cinestar Quốc Thanh',
        cinemaCity: 'TP.HCM',
        dayOffset: 3,
        hour: 18,
        minute: 15,
        price: 79000,
        format: 'Gốc tiếng Việt',
      ),
      st(
        id: 12,
        movieId: 4,
        movieTitle: 'Kung Fu Panda 4',
        durationMin: 94,
        theaterId: 6,
        theaterName: 'Phòng 01 - 2D',
        hallType: '2D',
        cinemaId: 5,
        cinemaName: 'Beta Cinemas Mỹ Đình',
        cinemaCity: 'Hà Nội',
        dayOffset: 4,
        hour: 15,
        minute: 45,
        price: 69000,
        format: 'Lồng tiếng Việt',
      ),
      st(
        id: 13,
        movieId: 1,
        movieTitle: 'Dune: Hành Tinh Cát - Phần 2',
        durationMin: 166,
        theaterId: 1,
        theaterName: 'Phòng 01 - IMAX',
        hallType: 'IMAX',
        cinemaId: 1,
        cinemaName: 'CGV Vincom Center Bà Triệu',
        cinemaCity: 'Hà Nội',
        dayOffset: 5,
        hour: 19,
        minute: 30,
        price: 145000,
        format: 'IMAX Phụ đề Việt',
      ),
      st(
        id: 14,
        movieId: 3,
        movieTitle: 'Mai',
        durationMin: 131,
        theaterId: 5,
        theaterName: 'Phòng 01 - 4DX',
        hallType: '4DX',
        cinemaId: 4,
        cinemaName: 'BHD Star Bitexco',
        cinemaCity: 'TP.HCM',
        dayOffset: 6,
        hour: 20,
        minute: 0,
        price: 125000,
        format: '4DX Gốc tiếng Việt',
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

  static const List<ComboItemModel> demoCombos = [
    ComboItemModel(
      id: 'combo_solo',
      name: 'Combo Solo Bắp Ngọt',
      description: '1 Bắp lớn Caramel/Phô mai + 1 Nước ngọt 32oz',
      price: 79000,
    ),
    ComboItemModel(
      id: 'combo_couple',
      name: 'Combo Couple Sweetbox',
      description: '1 Bắp lớn + 2 Nước ngọt 32oz tặng kèm topping bơ',
      price: 139000,
    ),
    ComboItemModel(
      id: 'combo_family',
      name: 'Combo Gia Đình CineMate',
      description: '2 Bắp lớn + 4 Nước ngọt 32oz + 1 Khoai tây lắc',
      price: 219000,
    ),
  ];

  static const List<VoucherInfoModel> demoVouchers = [
    VoucherInfoModel(
      code: 'CINEMATE20',
      discountPercent: 20,
      description: 'Giảm 20% tổng hóa đơn cho thành viên CineMate',
    ),
    VoucherInfoModel(
      code: 'MOVEEK15',
      discountPercent: 15,
      description: 'Ưu đãi 15% đặt vé online cuối tuần',
    ),
    VoucherInfoModel(
      code: 'STUDENT10',
      discountPercent: 10,
      description: 'Đồng giá HSSV — giảm thêm 10%',
    ),
  ];

  static SeatMapModel buildDemoSeatMap(
    ShowtimeModel showtime,
    Set<String> extraBooked,
  ) {
    final offset = showtime.id % 3;
    final booked = <String>{
      'B${3 + offset}',
      'C${4 + offset}',
      'C${5 + offset}',
      'E${5 + offset}',
      'E${6 + offset}',
      ...extraBooked,
    }.toList()
      ..sort();

    return SeatMapModel(
      showtimeId: showtime.id,
      movieTitle: showtime.movieTitle,
      cinemaName: showtime.cinemaName,
      theaterName: showtime.theaterName,
      startTime: showtime.startTime,
      basePrice: showtime.price,
      vipSurcharge: 15000,
      coupleSurcharge: 30000,
      rows: const ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'],
      cols: 10,
      vipRows: const ['D', 'E', 'F'],
      coupleRows: const ['H'],
      bookedSeats: booked,
      combos: demoCombos,
      vouchers: demoVouchers,
    );
  }

  static List<ArticleModel> buildArticles() {
    final now = DateTime.now();
    return [
      ArticleModel(
        id: 1,
        title:
            'Dune: Phần 2 càn quét phòng vé IMAX cuối tuần với 96% đánh giá hài lòng',
        slug: 'dune-phan-2-can-quet-phong-ve-imax',
        category: 'news',
        summary:
            'Siêu phẩm khoa học viễn tưởng của Denis Villeneuve dẫn đầu tỷ lệ lấp đầy phòng chiếu IMAX tại TP.HCM và Hà Nội.',
        content:
            'Theo số liệu cộng đồng CineMate, Dune: Hành Tinh Cát - Phần 2 đang đạt 96% mức độ hài lòng nhờ phần hình ảnh IMAX tỷ lệ 1.43:1 choáng ngợp và nhạc nền từ Hans Zimmer.\n\n'
            'Các suất chiếu khung giờ vàng 19:00 - 21:00 tại CGV Bà Triệu và BHD Star Bitexco ghi nhận tỷ lệ đặt ghế VIP (hàng D-F) vượt 85%. Khán giả được khuyến nghị đặt trước ít nhất 1 ngày để giữ vị trí trung tâm.',
        authorName: 'Minh Khôi • Tin Điện Ảnh',
        movieId: 1,
        viewCount: 1480,
        publishedAt: now.subtract(const Duration(hours: 3)),
      ),
      ArticleModel(
        id: 2,
        title:
            '[Ưu đãi] Nhập mã CINEMATE20 giảm ngay 20% vé xem phim + Combo Bắp Nước',
        slug: 'uu-dai-ma-cinemate20-giam-20-phan-tram',
        category: 'promo',
        summary:
            'Áp dụng cho mọi suất chiếu 2D, IMAX và 4DX trên ứng dụng CineMate khi thanh toán qua MoMo, ZaloPay hoặc VNPay.',
        content:
            'Tin vui cho các mọt phim! Khi đặt vé chọn ghế trực tiếp trên CineMate, bạn chỉ cần nhập mã CINEMATE20 ở bước Thanh toán để được giảm trực tiếp 20% tổng hóa đơn (bao gồm cả vé VIP, Sweetbox và Combo Bắp Nước).\n\n'
            'Ngoài ra, bạn còn có thể dùng thêm mã MOVEEK15 (giảm 15% cuối tuần) hoặc STUDENT10 (giảm 10% dành cho học sinh - sinh viên).',
        authorName: 'CineMate Rewards',
        viewCount: 2310,
        publishedAt: now.subtract(const Duration(hours: 8)),
      ),
      ArticleModel(
        id: 3,
        title:
            'Đánh giá Lật Mặt 7: Một Điều Ước — Vì sao khán giả rạp Việt chấm 94% tích cực?',
        slug: 'danh-gia-lat-mat-7-mot-dieu-uoc',
        category: 'review',
        summary:
            'Không cần cảnh hành động cháy nổ, Lý Hải vẫn chạm tới trái tim khán giả mọi lứa tuổi bằng câu chuyện gia đình dung dị.',
        content:
            'Lật Mặt 7 lựa chọn nhịp kể chậm rãi, tôn vinh tình mẫu tử và sự hy sinh thầm lặng của người mẹ ở vùng quê.\n\n'
            'Điểm sáng lớn nhất nằm ở diễn xuất đồng đều của dàn diễn viên nhiều thế hệ và cách xử lý nút thắt nhẹ nhàng, không bi lụy quá đà. Đây là lựa chọn hàng đầu cho buổi xem phim cuối tuần cùng gia đình.',
        authorName: 'Ngọc Hân • Phê Bình Phim',
        movieId: 5,
        viewCount: 1890,
        publishedAt: now.subtract(const Duration(days: 1)),
      ),
      ArticleModel(
        id: 4,
        title:
            'Top 5 rạp có màn hình lớn & âm thanh chuẩn nhất TP.HCM và Hà Nội',
        slug: 'top-5-rap-man-hinh-lon-tphcm-ha-noi',
        category: 'news',
        summary:
            'So sánh nhanh trải nghiệm IMAX Laser, 4DX, Super Plex và mức giá vé bình dân tại Beta/Cinestar.',
        content:
            '1. CGV Vincom Center Bà Triệu (Hà Nội): Sở hữu phòng chiếu IMAX chuẩn quốc tế.\n'
            '2. BHD Star Bitexco (TP.HCM): Vị trí trung tâm Quận 1, nổi bật với phòng 4DX rung lắc.\n'
            '3. Lotte Cinema Landmark 72: Màn hình Super Plex rộng thoáng.\n'
            '4. Galaxy Nguyễn Du & Cinestar Quốc Thanh: Giá vé dễ tiếp cận, lịch chiếu dày.\n'
            '5. Beta Cinemas Mỹ Đình: Lựa chọn tiết kiệm hàng đầu cho sinh viên.',
        authorName: 'Tuấn Kiệt • Review Rạp',
        viewCount: 1125,
        publishedAt: now.subtract(const Duration(days: 2)),
      ),
      ArticleModel(
        id: 5,
        title:
            '[Video Spotlight] Hậu trường lồng tiếng Kung Fu Panda 4 và hành trình của Po',
        slug: 'video-hau-truong-kung-fu-panda-4',
        category: 'video',
        summary:
            'Cùng khám phá phòng thu cùng dàn nghệ sĩ lồng tiếng Việt và trích đoạn hành động đặc sắc nhất phần 4.',
        content:
            'Kung Fu Panda 4 mang lại nguồn năng lượng tươi mới với nhân vật cáo Zhen lém lỉnh cùng kẻ phản diện Tắc Kè Hoa đầy biến hóa.\n\n'
            'Phiên bản Lồng tiếng Việt được đầu tư chỉn chu về mảng hài hước, rất phù hợp cho trẻ em và nhóm bạn trẻ giải trí dịp cuối tuần.',
        authorName: 'CineMate Video',
        movieId: 4,
        viewCount: 960,
        publishedAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  static List<BookingModel> buildDemoBookings(List<ShowtimeModel> showtimes) {
    if (showtimes.isEmpty) return [];
    final st = showtimes.first;
    return [
      BookingModel(
        id: 1,
        bookingCode: 'CM-882601',
        showtimeId: st.id,
        movieId: st.movieId,
        movieTitle: st.movieTitle,
        cinemaName: st.cinemaName,
        theaterName: st.theaterName,
        startTime: st.startTime,
        languageFormat: st.languageFormat,
        seats: const ['D4', 'D5'],
        combos: const [
          BookedComboItem(
            id: 'combo_couple',
            name: 'Combo Couple Sweetbox',
            qty: 1,
            price: 139000,
          ),
        ],
        voucherCode: 'CINEMATE20',
        discountAmount: 91800,
        totalAmount: 367200,
        paymentMethod: 'momo',
        status: 'confirmed',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }
}
