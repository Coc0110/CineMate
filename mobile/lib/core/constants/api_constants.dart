/// Khai báo URL gốc và toàn bộ endpoint kết nối CineMate REST API (`/api/v1`).
class ApiConstants {
  ApiConstants._();

  /// Mặc định 10.0.2.2 trỏ về localhost máy host khi chạy trên Android Emulator.
  static const String emulatorBaseUrl = 'http://10.0.2.2:8000/api/v1';

  /// Địa chỉ localhost khi chạy Flutter Desktop / iOS Simulator / Test trên máy phát triển.
  static const String localhostBaseUrl = 'http://127.0.0.1:8000/api/v1';

  static const String health = '/health';

  // Auth & RBAC
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authMe = '/auth/me';

  // Movies, Genres & Watchlist
  static const String genres = '/genres';
  static const String movies = '/movies';
  static String movieDetail(int movieId) => '/movies/$movieId';
  static const String watchlist = '/watchlist';
  static String watchlistItem(int movieId) => '/watchlist/$movieId';

  // Cinemas & Showtimes
  static const String cinemas = '/cinemas';
  static const String showtimes = '/showtimes';
  static String showtimeSeats(int showtimeId) => '/showtimes/$showtimeId/seats';

  // Bookings & E-Ticket
  static const String bookings = '/bookings';
  static const String myBookings = '/bookings/my';
  static String cancelBooking(int bookingId) => '/bookings/$bookingId/cancel';

  // News & Articles
  static const String articles = '/articles';
  static String articleDetail(int articleId) => '/articles/$articleId';

  // Reviews & Moderation
  static String movieReviews(int movieId) => '/movies/$movieId/reviews';
  static String reviewVote(int reviewId) => '/reviews/$reviewId/vote';
  static String reviewModerate(int reviewId) => '/reviews/$reviewId/moderate';
  static const String reviewModerationQueue = '/reviews/moderation/queue';

  // 5-Layer AI Chatbot
  static const String chatbotAsk = '/chatbot/ask';
  static String chatbotSession(int sessionId) => '/chatbot/sessions/$sessionId';
  static const String chatbotLogs = '/chatbot/logs';

  // Stats
  static const String statsOverview = '/stats/overview';
}
