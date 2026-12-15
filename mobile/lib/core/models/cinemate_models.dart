// Các Data Models bất biến (immutable) ánh xạ 1:1 với Pydantic v2 Schemas của FastAPI Backend.

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  final int id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String role;
  final bool isActive;
  final DateTime createdAt;

  bool get isModeratorOrAdmin => role == 'moderator' || role == 'admin';
  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      email: (json['email'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      role: (json['role'] as String?) ?? 'user',
      isActive: (json['is_active'] as bool?) ?? true,
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
    );
  }
}

class TokenResponseModel {
  const TokenResponseModel({
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  final String accessToken;
  final String tokenType;
  final UserModel user;

  factory TokenResponseModel.fromJson(Map<String, dynamic> json) {
    return TokenResponseModel(
      accessToken: (json['access_token'] as String?) ?? '',
      tokenType: (json['token_type'] as String?) ?? 'bearer',
      user: UserModel.fromJson((json['user'] as Map<String, dynamic>?) ?? const {}),
    );
  }
}

class GenreModel {
  const GenreModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description = '',
  });

  final int id;
  final String name;
  final String slug;
  final String description;

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      slug: (json['slug'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
    );
  }
}

class MovieModel {
  const MovieModel({
    required this.id,
    required this.title,
    this.originalTitle,
    required this.slug,
    required this.synopsis,
    required this.director,
    required this.castMembers,
    required this.durationMinutes,
    this.releaseDate,
    this.posterUrl,
    this.trailerUrl,
    required this.ageRating,
    required this.status,
    required this.avgRating,
    required this.reviewCount,
    required this.genres,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String? originalTitle;
  final String slug;
  final String synopsis;
  final String director;
  final String castMembers;
  final int durationMinutes;
  final DateTime? releaseDate;
  final String? posterUrl;
  final String? trailerUrl;
  final String ageRating;
  final String status;
  final double avgRating;
  final int reviewCount;
  final List<GenreModel> genres;
  final DateTime createdAt;

  String get statusLabel {
    switch (status) {
      case 'now_showing':
        return 'Đang chiếu';
      case 'coming_soon':
        return 'Sắp chiếu';
      case 'ended':
        return 'Đã ngừng chiếu';
      default:
        return status;
    }
  }

  bool get isComingSoon => status == 'coming_soon';
  bool get hasRating => !isComingSoon && avgRating > 0;

  /// Tỷ lệ % hài lòng theo chuẩn hiển thị Moveek (quy đổi từ thang điểm 5).
  int get satisfactionPercent =>
      hasRating ? ((avgRating / 5.0) * 100).round().clamp(0, 100) : 0;

  MovieModel copyWith({
    double? avgRating,
    int? reviewCount,
  }) {
    return MovieModel(
      id: id,
      title: title,
      originalTitle: originalTitle,
      slug: slug,
      synopsis: synopsis,
      director: director,
      castMembers: castMembers,
      durationMinutes: durationMinutes,
      releaseDate: releaseDate,
      posterUrl: posterUrl,
      trailerUrl: trailerUrl,
      ageRating: ageRating,
      status: status,
      avgRating: avgRating ?? this.avgRating,
      reviewCount: reviewCount ?? this.reviewCount,
      genres: genres,
      createdAt: createdAt,
    );
  }

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final rawGenres = (json['genres'] as List<dynamic>?) ?? const [];
    return MovieModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      originalTitle: json['original_title'] as String?,
      slug: (json['slug'] as String?) ?? '',
      synopsis: (json['synopsis'] as String?) ?? '',
      director: (json['director'] as String?) ?? '',
      castMembers: (json['cast_members'] as String?) ?? '',
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 90,
      releaseDate: _parseDateTime(json['release_date']),
      posterUrl: json['poster_url'] as String?,
      trailerUrl: json['trailer_url'] as String?,
      ageRating: (json['age_rating'] as String?) ?? 'P',
      status: (json['status'] as String?) ?? 'now_showing',
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      genres: rawGenres
          .whereType<Map<String, dynamic>>()
          .map(GenreModel.fromJson)
          .toList(),
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
    );
  }
}

class TheaterModel {
  const TheaterModel({
    required this.id,
    required this.cinemaId,
    required this.name,
    required this.hallType,
    required this.seatCapacity,
  });

  final int id;
  final int cinemaId;
  final String name;
  final String hallType;
  final int seatCapacity;

  factory TheaterModel.fromJson(Map<String, dynamic> json) {
    return TheaterModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      cinemaId: (json['cinema_id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      hallType: (json['hall_type'] as String?) ?? '2D',
      seatCapacity: (json['seat_capacity'] as num?)?.toInt() ?? 100,
    );
  }
}

class CinemaModel {
  const CinemaModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.address,
    required this.city,
    this.phone,
    this.theaters = const [],
  });

  final int id;
  final String name;
  final String brand;
  final String address;
  final String city;
  final String? phone;
  final List<TheaterModel> theaters;

  factory CinemaModel.fromJson(Map<String, dynamic> json) {
    final rawTheaters = (json['theaters'] as List<dynamic>?) ?? const [];
    return CinemaModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      brand: (json['brand'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      phone: json['phone'] as String?,
      theaters: rawTheaters
          .whereType<Map<String, dynamic>>()
          .map(TheaterModel.fromJson)
          .toList(),
    );
  }
}

class ShowtimeModel {
  const ShowtimeModel({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.theaterId,
    required this.theaterName,
    required this.hallType,
    required this.cinemaId,
    required this.cinemaName,
    required this.cinemaCity,
    required this.startTime,
    required this.endTime,
    required this.price,
    required this.languageFormat,
    required this.isActive,
  });

  final int id;
  final int movieId;
  final String movieTitle;
  final int theaterId;
  final String theaterName;
  final String hallType;
  final int cinemaId;
  final String cinemaName;
  final String cinemaCity;
  final DateTime startTime;
  final DateTime endTime;
  final double price;
  final String languageFormat;
  final bool isActive;

  factory ShowtimeModel.fromJson(Map<String, dynamic> json) {
    return ShowtimeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      movieId: (json['movie_id'] as num?)?.toInt() ?? 0,
      movieTitle: (json['movie_title'] as String?) ?? '',
      theaterId: (json['theater_id'] as num?)?.toInt() ?? 0,
      theaterName: (json['theater_name'] as String?) ?? '',
      hallType: (json['hall_type'] as String?) ?? '2D',
      cinemaId: (json['cinema_id'] as num?)?.toInt() ?? 0,
      cinemaName: (json['cinema_name'] as String?) ?? '',
      cinemaCity: (json['cinema_city'] as String?) ?? '',
      startTime: _parseDateTime(json['start_time']) ?? DateTime.now(),
      endTime: _parseDateTime(json['end_time']) ?? DateTime.now().add(const Duration(hours: 2)),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      languageFormat: (json['language_format'] as String?) ?? '',
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }
}

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.userId,
    required this.authorName,
    required this.title,
    required this.content,
    required this.rating,
    required this.isSpoiler,
    required this.status,
    required this.helpfulCount,
    this.moderationNote,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int movieId;
  final String movieTitle;
  final int userId;
  final String authorName;
  final String title;
  final String content;
  final int rating;
  final bool isSpoiler;
  final String status;
  final int helpfulCount;
  final String? moderationNote;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReviewModel copyWith({
    int? helpfulCount,
    String? status,
    String? moderationNote,
  }) {
    return ReviewModel(
      id: id,
      movieId: movieId,
      movieTitle: movieTitle,
      userId: userId,
      authorName: authorName,
      title: title,
      content: content,
      rating: rating,
      isSpoiler: isSpoiler,
      status: status ?? this.status,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      moderationNote: moderationNote ?? this.moderationNote,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      movieId: (json['movie_id'] as num?)?.toInt() ?? 0,
      movieTitle: (json['movie_title'] as String?) ?? '',
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      authorName: (json['author_name'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      isSpoiler: (json['is_spoiler'] as bool?) ?? false,
      status: (json['status'] as String?) ?? 'approved',
      helpfulCount: (json['helpful_count'] as num?)?.toInt() ?? 0,
      moderationNote: json['moderation_note'] as String?,
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(json['updated_at']) ?? DateTime.now(),
    );
  }
}

class ChatAskResponseModel {
  const ChatAskResponseModel({
    required this.sessionId,
    required this.reply,
    required this.intent,
    required this.provider,
    this.toolCalled,
    this.guardrailBlocked = false,
    this.blockReason,
    this.cached = false,
    this.latencyMs = 0,
  });

  final int sessionId;
  final String reply;
  final String intent;
  final String provider;
  final String? toolCalled;
  final bool guardrailBlocked;
  final String? blockReason;
  final bool cached;
  final int latencyMs;

  factory ChatAskResponseModel.fromJson(Map<String, dynamic> json) {
    return ChatAskResponseModel(
      sessionId: (json['session_id'] as num?)?.toInt() ?? 1,
      reply: (json['reply'] as String?) ?? '',
      intent: (json['intent'] as String?) ?? 'GENERAL',
      provider: (json['provider'] as String?) ?? 'local-tool',
      toolCalled: json['tool_called'] as String?,
      guardrailBlocked: (json['guardrail_blocked'] as bool?) ?? false,
      blockReason: json['block_reason'] as String?,
      cached: (json['cached'] as bool?) ?? false,
      latencyMs: (json['latency_ms'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChatUiMessage {
  const ChatUiMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.createdAt,
    this.intent,
    this.provider,
    this.toolCalled,
    this.guardrailBlocked = false,
    this.blockReason,
    this.cached = false,
    this.latencyMs,
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime createdAt;
  final String? intent;
  final String? provider;
  final String? toolCalled;
  final bool guardrailBlocked;
  final String? blockReason;
  final bool cached;
  final int? latencyMs;
}

class StatsOverviewModel {
  const StatsOverviewModel({
    required this.totalUsers,
    required this.totalMovies,
    required this.nowShowingMovies,
    required this.totalCinemas,
    required this.totalShowtimes,
    required this.totalReviews,
    required this.approvedReviews,
    required this.pendingReviews,
    required this.totalChatMessages,
    required this.blockedChatMessages,
  });

  final int totalUsers;
  final int totalMovies;
  final int nowShowingMovies;
  final int totalCinemas;
  final int totalShowtimes;
  final int totalReviews;
  final int approvedReviews;
  final int pendingReviews;
  final int totalChatMessages;
  final int blockedChatMessages;

  factory StatsOverviewModel.fromJson(Map<String, dynamic> json) {
    return StatsOverviewModel(
      totalUsers: (json['total_users'] as num?)?.toInt() ?? 0,
      totalMovies: (json['total_movies'] as num?)?.toInt() ?? 0,
      nowShowingMovies: (json['now_showing_movies'] as num?)?.toInt() ?? 0,
      totalCinemas: (json['total_cinemas'] as num?)?.toInt() ?? 0,
      totalShowtimes: (json['total_showtimes'] as num?)?.toInt() ?? 0,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      approvedReviews: (json['approved_reviews'] as num?)?.toInt() ?? 0,
      pendingReviews: (json['pending_reviews'] as num?)?.toInt() ?? 0,
      totalChatMessages: (json['total_chat_messages'] as num?)?.toInt() ?? 0,
      blockedChatMessages: (json['blocked_chat_messages'] as num?)?.toInt() ?? 0,
    );
  }
}

DateTime? _parseDateTime(dynamic value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

class ComboItemModel {
  const ComboItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  final String id;
  final String name;
  final String description;
  final double price;

  factory ComboItemModel.fromJson(Map<String, dynamic> json) {
    return ComboItemModel(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class VoucherInfoModel {
  const VoucherInfoModel({
    required this.code,
    required this.discountPercent,
    required this.description,
  });

  final String code;
  final int discountPercent;
  final String description;

  factory VoucherInfoModel.fromJson(Map<String, dynamic> json) {
    return VoucherInfoModel(
      code: (json['code'] as String?) ?? '',
      discountPercent: (json['discount_percent'] as num?)?.toInt() ?? 0,
      description: (json['description'] as String?) ?? '',
    );
  }
}

class SeatMapModel {
  const SeatMapModel({
    required this.showtimeId,
    required this.movieTitle,
    required this.cinemaName,
    required this.theaterName,
    required this.startTime,
    required this.basePrice,
    required this.vipSurcharge,
    required this.coupleSurcharge,
    required this.rows,
    required this.cols,
    required this.vipRows,
    required this.coupleRows,
    required this.bookedSeats,
    required this.combos,
    required this.vouchers,
  });

  final int showtimeId;
  final String movieTitle;
  final String cinemaName;
  final String theaterName;
  final DateTime startTime;
  final double basePrice;
  final double vipSurcharge;
  final double coupleSurcharge;
  final List<String> rows;
  final int cols;
  final List<String> vipRows;
  final List<String> coupleRows;
  final List<String> bookedSeats;
  final List<ComboItemModel> combos;
  final List<VoucherInfoModel> vouchers;

  double priceForSeat(String seatCode) {
    final row = seatCode.isNotEmpty ? seatCode[0].toUpperCase() : '';
    if (coupleRows.contains(row)) return basePrice + coupleSurcharge;
    if (vipRows.contains(row)) return basePrice + vipSurcharge;
    return basePrice;
  }

  factory SeatMapModel.fromJson(Map<String, dynamic> json) {
    return SeatMapModel(
      showtimeId: (json['showtime_id'] as num?)?.toInt() ?? 0,
      movieTitle: (json['movie_title'] as String?) ?? '',
      cinemaName: (json['cinema_name'] as String?) ?? '',
      theaterName: (json['theater_name'] as String?) ?? '',
      startTime: _parseDateTime(json['start_time']) ?? DateTime.now(),
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0.0,
      vipSurcharge: (json['vip_surcharge'] as num?)?.toDouble() ?? 15000.0,
      coupleSurcharge:
          (json['couple_surcharge'] as num?)?.toDouble() ?? 30000.0,
      rows: ((json['rows'] as List<dynamic>?) ?? const ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'])
          .map((e) => e.toString())
          .toList(),
      cols: (json['cols'] as num?)?.toInt() ?? 10,
      vipRows: ((json['vip_rows'] as List<dynamic>?) ?? const ['D', 'E', 'F'])
          .map((e) => e.toString())
          .toList(),
      coupleRows: ((json['couple_rows'] as List<dynamic>?) ?? const ['H'])
          .map((e) => e.toString())
          .toList(),
      bookedSeats: ((json['booked_seats'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString().toUpperCase())
          .toList(),
      combos: ((json['combos'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ComboItemModel.fromJson)
          .toList(),
      vouchers: ((json['vouchers'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(VoucherInfoModel.fromJson)
          .toList(),
    );
  }
}

class BookedComboItem {
  const BookedComboItem({
    required this.id,
    required this.name,
    required this.qty,
    required this.price,
  });

  final String id;
  final String name;
  final int qty;
  final double price;

  factory BookedComboItem.fromJson(Map<String, dynamic> json) {
    return BookedComboItem(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      qty: (json['qty'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class BookingModel {
  const BookingModel({
    required this.id,
    required this.bookingCode,
    required this.showtimeId,
    required this.movieId,
    required this.movieTitle,
    this.moviePosterUrl,
    required this.cinemaName,
    required this.theaterName,
    required this.startTime,
    required this.languageFormat,
    required this.seats,
    required this.combos,
    this.voucherCode,
    required this.discountAmount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final String bookingCode;
  final int showtimeId;
  final int movieId;
  final String movieTitle;
  final String? moviePosterUrl;
  final String cinemaName;
  final String theaterName;
  final DateTime startTime;
  final String languageFormat;
  final List<String> seats;
  final List<BookedComboItem> combos;
  final String? voucherCode;
  final double discountAmount;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;

  bool get isConfirmed => status == 'confirmed';

  BookingModel copyWith({String? status}) {
    return BookingModel(
      id: id,
      bookingCode: bookingCode,
      showtimeId: showtimeId,
      movieId: movieId,
      movieTitle: movieTitle,
      moviePosterUrl: moviePosterUrl,
      cinemaName: cinemaName,
      theaterName: theaterName,
      startTime: startTime,
      languageFormat: languageFormat,
      seats: seats,
      combos: combos,
      voucherCode: voucherCode,
      discountAmount: discountAmount,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingCode: (json['booking_code'] as String?) ?? '',
      showtimeId: (json['showtime_id'] as num?)?.toInt() ?? 0,
      movieId: (json['movie_id'] as num?)?.toInt() ?? 0,
      movieTitle: (json['movie_title'] as String?) ?? '',
      moviePosterUrl: json['movie_poster_url'] as String?,
      cinemaName: (json['cinema_name'] as String?) ?? '',
      theaterName: (json['theater_name'] as String?) ?? '',
      startTime: _parseDateTime(json['start_time']) ?? DateTime.now(),
      languageFormat: (json['language_format'] as String?) ?? '',
      seats: ((json['seats'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      combos: ((json['combos'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(BookedComboItem.fromJson)
          .toList(),
      voucherCode: json['voucher_code'] as String?,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: (json['payment_method'] as String?) ?? 'momo',
      status: (json['status'] as String?) ?? 'confirmed',
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
    );
  }
}

class ArticleModel {
  const ArticleModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.category,
    required this.summary,
    required this.content,
    this.coverUrl,
    required this.authorName,
    this.movieId,
    required this.viewCount,
    required this.publishedAt,
  });

  final int id;
  final String title;
  final String slug;
  final String category;
  final String summary;
  final String content;
  final String? coverUrl;
  final String authorName;
  final int? movieId;
  final int viewCount;
  final DateTime publishedAt;

  String get categoryLabel {
    switch (category) {
      case 'news':
        return 'Tin điện ảnh';
      case 'review':
        return 'Đánh giá';
      case 'promo':
        return 'Khuyến mãi';
      case 'video':
        return 'Video';
      default:
        return 'Tin tức';
    }
  }

  ArticleModel copyWith({int? viewCount}) {
    return ArticleModel(
      id: id,
      title: title,
      slug: slug,
      category: category,
      summary: summary,
      content: content,
      coverUrl: coverUrl,
      authorName: authorName,
      movieId: movieId,
      viewCount: viewCount ?? this.viewCount,
      publishedAt: publishedAt,
    );
  }

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      slug: (json['slug'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'news',
      summary: (json['summary'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      authorName: (json['author_name'] as String?) ?? 'CineMate',
      movieId: (json['movie_id'] as num?)?.toInt(),
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      publishedAt: _parseDateTime(json['published_at']) ?? DateTime.now(),
    );
  }
}
