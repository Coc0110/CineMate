import 'package:flutter/material.dart';

import '../constants/api_constants.dart';
import '../data/demo_seed_data.dart';
import '../models/cinemate_models.dart';
import '../network/api_client.dart';

/// Quản lý toàn bộ trạng thái ứng dụng CineMate theo mô hình `ChangeNotifier`.
/// Kết nối trực tiếp tới FastAPI Backend (`/api/v1`) và tự động hỗ trợ chế độ Offline Demo.
class CineMateController extends ChangeNotifier {
  CineMateController({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  ThemeMode _themeMode = ThemeMode.dark;
  bool _isLoading = false;
  bool _isBackendOnline = false;
  String? _errorMessage;

  UserModel? _currentUser;
  List<GenreModel> _genres = List<GenreModel>.from(DemoSeedData.genres);
  List<MovieModel> _movies = DemoSeedData.buildMovies();
  List<CinemaModel> _cinemas = List<CinemaModel>.from(DemoSeedData.cinemas);
  List<ShowtimeModel> _showtimes = DemoSeedData.buildShowtimes();
  final List<ReviewModel> _allReviews = DemoSeedData.buildReviews();
  final Set<int> _watchlistIds = <int>{6};
  StatsOverviewModel? _statsOverview;

  // Filters
  String _searchQuery = '';
  String? _selectedGenreSlug;
  String? _selectedMovieStatus;
  String _sortBy = 'rating';
  String _selectedCity = 'Tất cả';

  // Chatbot 5-layer state
  int? _chatSessionId;
  bool _isChatSending = false;
  final List<ChatUiMessage> _chatMessages = <ChatUiMessage>[
    ChatUiMessage(
      id: 'welcome-bot',
      isUser: false,
      text:
          'Xin chào! Mình là trợ lý điện ảnh CineMate AI (kiến trúc 5 lớp bảo vệ).\n'
          'Bạn có thể hỏi về phim đang chiếu, rạp CGV/Lotte/Galaxy/BHD Star Bitexco, hoặc thử nhập câu hỏi ngoài phạm vi để kiểm tra lớp Guardrail!',
      createdAt: DateTime.now(),
      intent: 'GREETING',
      provider: 'guardrail-ready',
      toolCalled: 'none',
      latencyMs: 5,
    ),
  ];

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLoading => _isLoading;
  bool get isBackendOnline => _isBackendOnline;
  String get apiBaseUrl => _apiClient.baseUrl;
  String? get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;
  List<GenreModel> get genres => List<GenreModel>.unmodifiable(_genres);
  List<CinemaModel> get cinemas => List<CinemaModel>.unmodifiable(_cinemas);
  List<ChatUiMessage> get chatMessages =>
      List<ChatUiMessage>.unmodifiable(_chatMessages);
  bool get isChatSending => _isChatSending;
  StatsOverviewModel? get statsOverview => _statsOverview;

  String get searchQuery => _searchQuery;
  String? get selectedGenreSlug => _selectedGenreSlug;
  String? get selectedMovieStatus => _selectedMovieStatus;
  String get sortBy => _sortBy;
  String get selectedCity => _selectedCity;

  bool isInWatchlist(int movieId) => _watchlistIds.contains(movieId);

  List<MovieModel> get watchlistMovies =>
      _movies.where((m) => _watchlistIds.contains(m.id)).toList();

  List<MovieModel> get filteredMovies {
    final query = _searchQuery.trim().toLowerCase();
    final matched = _movies.where((m) {
      if (query.isNotEmpty) {
        final haystack =
            '${m.title} ${m.originalTitle ?? ''} ${m.director} ${m.synopsis}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      if (_selectedGenreSlug != null && _selectedGenreSlug!.isNotEmpty) {
        final hasGenre = m.genres.any((g) => g.slug == _selectedGenreSlug);
        if (!hasGenre) return false;
      }
      if (_selectedMovieStatus != null && _selectedMovieStatus!.isNotEmpty) {
        if (m.status != _selectedMovieStatus) return false;
      }
      return true;
    }).toList();

    matched.sort((a, b) {
      switch (_sortBy) {
        case 'title':
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case 'latest':
          final aDate = a.releaseDate ?? a.createdAt;
          final bDate = b.releaseDate ?? b.createdAt;
          return bDate.compareTo(aDate);
        default:
          return b.avgRating.compareTo(a.avgRating);
      }
    });
    return matched;
  }

  MovieModel? get featuredMovie {
    if (_movies.isEmpty) return null;
    final nowShowing =
        _movies.where((m) => m.status == 'now_showing').toList();
    final pool = nowShowing.isNotEmpty ? nowShowing : _movies;
    final sorted = [...pool]
      ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
    return sorted.first;
  }

  List<ShowtimeModel> showtimesForMovie(int movieId) =>
      _showtimes.where((s) => s.movieId == movieId).toList();

  List<ShowtimeModel> get filteredShowtimes {
    if (_selectedCity == 'Tất cả') {
      return List<ShowtimeModel>.unmodifiable(_showtimes);
    }
    return _showtimes
        .where((s) =>
            s.cinemaCity.toLowerCase().contains(_selectedCity.toLowerCase()))
        .toList();
  }

  List<ReviewModel> reviewsForMovie(int movieId, {bool includePending = false}) {
    return _allReviews.where((r) {
      if (r.movieId != movieId) return false;
      if (!includePending && r.status != 'approved') return false;
      return true;
    }).toList()
      ..sort((a, b) => b.helpfulCount.compareTo(a.helpfulCount));
  }

  List<ReviewModel> get moderationQueueReviews =>
      List<ReviewModel>.unmodifiable(_allReviews);

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void selectGenre(String? slug) {
    _selectedGenreSlug = _selectedGenreSlug == slug ? null : slug;
    notifyListeners();
  }

  void selectMovieStatus(String? status) {
    _selectedMovieStatus = _selectedMovieStatus == status ? null : status;
    notifyListeners();
  }

  void setSortBy(String sortBy) {
    if (_sortBy == sortBy) return;
    _sortBy = sortBy;
    notifyListeners();
  }

  void setSelectedCity(String city) {
    if (_selectedCity == city) return;
    _selectedCity = city;
    notifyListeners();
  }

  /// Thử đồng bộ toàn bộ dữ liệu thật từ FastAPI Backend;
  /// tự động thử cả `10.0.2.2` (Android Emulator) và `127.0.0.1` (Windows/Local).
  Future<bool> refreshFromBackend({String? customBaseUrl}) async {
    if (customBaseUrl != null && customBaseUrl.trim().isNotEmpty) {
      _apiClient.setBaseUrl(customBaseUrl);
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final candidateUrls = customBaseUrl != null && customBaseUrl.trim().isNotEmpty
        ? <String>[_apiClient.baseUrl]
        : <String>{
            _apiClient.baseUrl,
            ApiConstants.emulatorBaseUrl,
            ApiConstants.localhostBaseUrl,
          }.toList();

    try {
      for (final url in candidateUrls) {
        try {
          _apiClient.setBaseUrl(url);
          await _apiClient.get(ApiConstants.health);
          final genresJson = await _apiClient.get(ApiConstants.genres);
          final moviesJson = await _apiClient.get(
            ApiConstants.movies,
            queryParameters: {'limit': '100'},
          );
          final cinemasJson = await _apiClient.get(ApiConstants.cinemas);
          final showtimesJson = await _apiClient.get(ApiConstants.showtimes);

          if (genresJson is List) {
            _genres = genresJson
                .whereType<Map<String, dynamic>>()
                .map(GenreModel.fromJson)
                .toList();
          }
          if (moviesJson is Map<String, dynamic> && moviesJson['items'] is List) {
            final totalMovies = (moviesJson['total'] as num?)?.toInt() ?? 0;
            final allMovies = (moviesJson['items'] as List)
                .whereType<Map<String, dynamic>>()
                .map(MovieModel.fromJson)
                .toList();
            while (allMovies.length < totalMovies) {
              final nextPage = await _apiClient.get(
                ApiConstants.movies,
                queryParameters: {
                  'limit': '100',
                  'offset': '${allMovies.length}',
                },
              );
              if (nextPage is! Map<String, dynamic> ||
                  nextPage['items'] is! List) {
                break;
              }
              final nextItems = (nextPage['items'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(MovieModel.fromJson)
                  .toList();
              if (nextItems.isEmpty) break;
              allMovies.addAll(nextItems);
            }
            _movies = allMovies;
          }
          if (cinemasJson is List) {
            _cinemas = cinemasJson
                .whereType<Map<String, dynamic>>()
                .map(CinemaModel.fromJson)
                .toList();
          }
          if (showtimesJson is List) {
            _showtimes = showtimesJson
                .whereType<Map<String, dynamic>>()
                .map(ShowtimeModel.fromJson)
                .toList();
          }

          _isBackendOnline = true;
          await _syncUserDataIfSignedIn();
          return true;
        } catch (_) {
          // Thử URL ứng viên tiếp theo.
        }
      }
      _isBackendOnline = false;
      _errorMessage =
          'Chưa kết nối được FastAPI Backend (${_apiClient.baseUrl}).';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncUserDataIfSignedIn() async {
    if (_currentUser == null || _apiClient.accessToken == null) return;
    try {
      final watchlistJson = await _apiClient.get(ApiConstants.watchlist);
      if (watchlistJson is List) {
        _watchlistIds
          ..clear()
          ..addAll(
            watchlistJson
                .whereType<Map<String, dynamic>>()
                .map((e) => (e['id'] as num).toInt()),
          );
      }
      if (_currentUser!.isAdmin) {
        final statsJson = await _apiClient.get(ApiConstants.statsOverview);
        if (statsJson is Map<String, dynamic>) {
          _statsOverview = StatsOverviewModel.fromJson(statsJson);
        }
      }
    } catch (_) {
      // Giữ trạng thái local nếu một endpoint phụ lỗi.
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiClient.post(
        ApiConstants.authLogin,
        body: {'email': email.trim(), 'password': password},
      );
      if (data is Map<String, dynamic>) {
        final tokenRes = TokenResponseModel.fromJson(data);
        _apiClient.setAccessToken(tokenRes.accessToken);
        _currentUser = tokenRes.user;
        _isBackendOnline = true;
        await _syncUserDataIfSignedIn();
        return null;
      }
      return 'Phản hồi đăng nhập không hợp lệ.';
    } on ApiException catch (e) {
      // Nếu lỗi 401/403 từ backend thật thì báo lỗi đúng từ server.
      if (e.statusCode != null) {
        return e.message;
      }
      // Nếu backend chưa bật -> cho phép dùng tài khoản demo tương ứng khi khớp mẫu.
      return _fallbackDemoLogin(email.trim());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String? _fallbackDemoLogin(String email) {
    if (email == 'admin@cinemate.vn') {
      _currentUser = DemoSeedData.demoUserByRole('admin');
      return null;
    }
    if (email == 'mod@cinemate.vn') {
      _currentUser = DemoSeedData.demoUserByRole('moderator');
      return null;
    }
    if (email == 'user1@cinemate.vn' || email == 'user2@cinemate.vn') {
      _currentUser = DemoSeedData.demoUserByRole('user');
      return null;
    }
    return 'Backend chưa chạy. Bạn có thể bấm "Đăng nhập nhanh Demo" hoặc bật FastAPI tại $_baseUrlHint.';
  }

  String get _baseUrlHint => _apiClient.baseUrl;

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiClient.post(
        ApiConstants.authRegister,
        body: {
          'full_name': fullName.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
      if (data is Map<String, dynamic>) {
        final tokenRes = TokenResponseModel.fromJson(data);
        _apiClient.setAccessToken(tokenRes.accessToken);
        _currentUser = tokenRes.user;
        _isBackendOnline = true;
        return null;
      }
      return 'Không thể tạo tài khoản.';
    } on ApiException catch (e) {
      if (e.statusCode != null) {
        return e.message;
      }
      // Offline Demo Mode: tạo tài khoản local để user trải nghiệm UI.
      _currentUser = UserModel(
        id: 99,
        email: email.trim(),
        fullName: fullName.trim(),
        role: 'user',
        isActive: true,
        createdAt: DateTime.now(),
      );
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void quickDemoLogin(String role) {
    _currentUser = DemoSeedData.demoUserByRole(role);
    _apiClient.setAccessToken(null);
    if (_currentUser!.isAdmin) {
      _statsOverview = StatsOverviewModel(
        totalUsers: 4,
        totalMovies: _movies.length,
        nowShowingMovies:
            _movies.where((m) => m.status == 'now_showing').length,
        totalCinemas: _cinemas.length,
        totalShowtimes: _showtimes.length,
        totalReviews: _allReviews.length,
        approvedReviews:
            _allReviews.where((r) => r.status == 'approved').length,
        pendingReviews: _allReviews.where((r) => r.status == 'pending').length,
        totalChatMessages: _chatMessages.length,
        blockedChatMessages:
            _chatMessages.where((m) => m.guardrailBlocked).length,
      );
    }
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    _apiClient.setAccessToken(null);
    _statsOverview = null;
    notifyListeners();
  }

  Future<bool> toggleWatchlist(int movieId) async {
    final alreadySaved = _watchlistIds.contains(movieId);
    if (alreadySaved) {
      _watchlistIds.remove(movieId);
    } else {
      _watchlistIds.add(movieId);
    }
    notifyListeners();

    if (_isBackendOnline && _apiClient.accessToken != null) {
      try {
        if (alreadySaved) {
          await _apiClient.delete(ApiConstants.watchlistItem(movieId));
        } else {
          await _apiClient.post(ApiConstants.watchlistItem(movieId));
        }
      } catch (_) {
        // Giữ trải nghiệm mượt nếu mạng gián đoạn tạm thời.
      }
    }
    return !alreadySaved;
  }

  Future<List<ReviewModel>> fetchMovieReviews(int movieId) async {
    if (_isBackendOnline) {
      try {
        final data = await _apiClient.get(ApiConstants.movieReviews(movieId));
        if (data is List) {
          final remoteReviews = data
              .whereType<Map<String, dynamic>>()
              .map(ReviewModel.fromJson)
              .toList();
          _allReviews.removeWhere((r) => r.movieId == movieId);
          _allReviews.addAll(remoteReviews);
          notifyListeners();
          return remoteReviews;
        }
      } catch (_) {
        // Fallback xuống cache local.
      }
    }
    return reviewsForMovie(
      movieId,
      includePending: _currentUser?.isModeratorOrAdmin ?? false,
    );
  }

  Future<String?> submitReview({
    required int movieId,
    required String title,
    required String content,
    required int rating,
    required bool isSpoiler,
  }) async {
    final user = _currentUser;
    if (user == null) {
      return 'Vui lòng đăng nhập ở tab Tài khoản để gửi bài đánh giá.';
    }

    if (_isBackendOnline && _apiClient.accessToken != null) {
      try {
        final res = await _apiClient.post(
          ApiConstants.movieReviews(movieId),
          body: {
            'title': title.trim(),
            'content': content.trim(),
            'rating': rating,
            'is_spoiler': isSpoiler,
          },
        );
        if (res is Map<String, dynamic>) {
          final created = ReviewModel.fromJson(res);
          _allReviews.insert(0, created);
          _recalculateMovieStatsLocal(movieId);
          notifyListeners();
          return null;
        }
      } on ApiException catch (e) {
        if (e.statusCode != null) {
          return e.message;
        }
      }
    }

    // Offline Fallback
    final movie = _movies.firstWhere((m) => m.id == movieId);
    final now = DateTime.now();
    final created = ReviewModel(
      id: _allReviews.length + 100,
      movieId: movieId,
      movieTitle: movie.title,
      userId: user.id,
      authorName: user.fullName,
      title: title.trim(),
      content: content.trim(),
      rating: rating,
      isSpoiler: isSpoiler,
      status: 'approved',
      helpfulCount: 0,
      createdAt: now,
      updatedAt: now,
    );
    _allReviews.insert(0, created);
    _recalculateMovieStatsLocal(movieId);
    notifyListeners();
    return null;
  }

  Future<String?> voteReviewHelpful(ReviewModel review) async {
    final idx = _allReviews.indexWhere((r) => r.id == review.id);
    if (idx == -1) return null;

    if (_isBackendOnline && _apiClient.accessToken != null) {
      try {
        final res = await _apiClient.post(
          ApiConstants.reviewVote(review.id),
          body: {'is_helpful': true},
        );
        if (res is Map<String, dynamic>) {
          _allReviews[idx] = ReviewModel.fromJson(res);
          notifyListeners();
          return null;
        }
      } on ApiException catch (e) {
        if (e.statusCode == 401) {
          return 'Vui lòng đăng nhập để bình chọn hữu ích.';
        }
      }
    }

    _allReviews[idx] = review.copyWith(helpfulCount: review.helpfulCount + 1);
    notifyListeners();
    return null;
  }

  Future<void> moderateReview({
    required ReviewModel review,
    required String status,
    String? note,
  }) async {
    final idx = _allReviews.indexWhere((r) => r.id == review.id);
    if (idx == -1) return;

    if (_isBackendOnline && _apiClient.accessToken != null) {
      try {
        final res = await _apiClient.patch(
          ApiConstants.reviewModerate(review.id),
          body: {'status': status, 'moderation_note': note},
        );
        if (res is Map<String, dynamic>) {
          _allReviews[idx] = ReviewModel.fromJson(res);
          _recalculateMovieStatsLocal(review.movieId);
          notifyListeners();
          return;
        }
      } catch (_) {
        // Fallback local update.
      }
    }

    _allReviews[idx] = review.copyWith(status: status, moderationNote: note);
    _recalculateMovieStatsLocal(review.movieId);
    notifyListeners();
  }

  void _recalculateMovieStatsLocal(int movieId) {
    final approved = _allReviews
        .where((r) => r.movieId == movieId && r.status == 'approved')
        .toList();
    final idx = _movies.indexWhere((m) => m.id == movieId);
    if (idx == -1) return;
    if (approved.isEmpty) {
      _movies[idx] = _movies[idx].copyWith(avgRating: 0.0, reviewCount: 0);
      return;
    }
    final totalStars = approved.fold<int>(0, (sum, r) => sum + r.rating);
    final avg = totalStars / approved.length;
    _movies[idx] = _movies[idx].copyWith(
      avgRating: double.parse(avg.toStringAsFixed(1)),
      reviewCount: approved.length,
    );
  }

  Future<void> sendChatMessage(String rawMessage) async {
    final text = rawMessage.trim();
    if (text.isEmpty || _isChatSending) return;

    _chatMessages.add(
      ChatUiMessage(
        id: 'u-${DateTime.now().microsecondsSinceEpoch}',
        isUser: true,
        text: text,
        createdAt: DateTime.now(),
      ),
    );
    _isChatSending = true;
    notifyListeners();

    try {
      ChatAskResponseModel response;
      try {
        final data = await _apiClient.post(
          ApiConstants.chatbotAsk,
          body: {
            'message': text,
            if (_chatSessionId != null) 'session_id': _chatSessionId,
          },
        );
        if (data is Map<String, dynamic>) {
          response = ChatAskResponseModel.fromJson(data);
          _chatSessionId = response.sessionId;
          _isBackendOnline = true;
        } else {
          response = DemoSeedData.simulateChatbot(
            prompt: text,
            movies: _movies,
            showtimes: _showtimes,
          );
        }
      } catch (_) {
        response = DemoSeedData.simulateChatbot(
          prompt: text,
          movies: _movies,
          showtimes: _showtimes,
        );
      }

      _chatMessages.add(
        ChatUiMessage(
          id: 'b-${DateTime.now().microsecondsSinceEpoch}',
          isUser: false,
          text: response.reply,
          createdAt: DateTime.now(),
          intent: response.intent,
          provider: response.provider,
          toolCalled: response.toolCalled,
          guardrailBlocked: response.guardrailBlocked,
          blockReason: response.blockReason,
          cached: response.cached,
          latencyMs: response.latencyMs,
        ),
      );
    } finally {
      _isChatSending = false;
      notifyListeners();
    }
  }
}

/// InheritedNotifier giúp các màn hình lắng nghe trực tiếp `CineMateController`.
class CineMateScope extends InheritedNotifier<CineMateController> {
  const CineMateScope({
    super.key,
    required CineMateController controller,
    required super.child,
  }) : super(notifier: controller);

  static CineMateController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<CineMateScope>();
    assert(scope != null, 'Không tìm thấy CineMateScope trong cây Widget.');
    return scope!.notifier!;
  }
}
