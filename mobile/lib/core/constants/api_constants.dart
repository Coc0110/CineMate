/// Khai báo URL gốc và các endpoint kết nối CineMate REST API.
class ApiConstants {
  ApiConstants._();

  // Dùng 10.0.2.2 khi chạy trên Android Emulator để trỏ về localhost máy host
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  static const String health = '/health';
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String movies = '/movies';
  static const String showtimes = '/showtimes';
  static const String reviews = '/reviews';
  static const String chatbot = '/chatbot/ask';
}
