import 'package:flutter/material.dart';

import '../../core/constants/api_constants.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/section_header.dart';
import '../booking/my_tickets_screen.dart';
import '../reviews/moderation_queue_sheet.dart';

/// Màn hình Tài khoản, Đăng nhập/Đăng ký, Demo RBAC 1-chạm và cấu hình Backend API.
class AuthProfileScreen extends StatefulWidget {
  const AuthProfileScreen({super.key});

  @override
  State<AuthProfileScreen> createState() => _AuthProfileScreenState();
}

class _AuthProfileScreenState extends State<AuthProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final TextEditingController _baseUrlController;

  bool _isRegisterMode = false;
  String? _authMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _baseUrlController =
        TextEditingController(text: ApiConstants.emulatorBaseUrl);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentUrl = CineMateScope.of(context).apiBaseUrl;
    if (_baseUrlController.text != currentUrl) {
      _baseUrlController.text = currentUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _baseUrlController.dispose();
    super.dispose();
  }

  Future<void> _submitAuth() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = CineMateScope.of(context);
    setState(() {
      _authMessage = null;
      _isError = false;
    });

    final String? err;
    if (_isRegisterMode) {
      err = await controller.register(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      err = await controller.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }

    if (!mounted) return;
    setState(() {
      _isError = err != null;
      _authMessage = err ??
          (_isRegisterMode
              ? 'Đăng ký và đăng nhập thành công!'
              : 'Đăng nhập thành công!');
    });
  }

  Future<void> _testConnection(String? overrideUrl) async {
    final target = overrideUrl ?? _baseUrlController.text;
    _baseUrlController.text = target;
    final ok =
        await CineMateScope.of(context).refreshFromBackend(customBaseUrl: target);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Đã kết nối thành công FastAPI Backend ($target)!'
              : 'Không kết nối được $target — đang dùng Offline Demo Mode.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final user = controller.currentUser;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        children: [
          SectionHeader(
            title: user == null ? 'Tài khoản CineMate' : 'Hồ sơ của bạn',
            subtitle: user == null
                ? 'Đăng nhập để đồng bộ Watchlist, viết đánh giá và trải nghiệm RBAC'
                : 'Phiên làm việc hiện tại & công cụ theo vai trò',
          ),
          const SizedBox(height: 16),

          if (user != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppTokens.primary,
                          child: Text(
                            user.fullName.isNotEmpty
                                ? user.fullName[0].toUpperCase()
                                : 'C',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                user.email,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        _RoleChip(role: user.role),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (user.isModeratorOrAdmin) ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTokens.aiViolet,
                          ),
                          onPressed: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => const ModerationQueueSheet(),
                            );
                          },
                          icon: const Icon(Icons.shield_rounded),
                          label: const Text('Mở Hàng đợi Kiểm duyệt Review'),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (user.isAdmin && controller.statsOverview != null) ...[
                      const SizedBox(height: 6),
                      _AdminStatsGrid(stats: controller.statsOverview!),
                      const SizedBox(height: 12),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: controller.logout,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Đăng xuất'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment<bool>(
                            value: false,
                            label: Text('Đăng nhập'),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text('Đăng ký'),
                          ),
                        ],
                        selected: {_isRegisterMode},
                        onSelectionChanged: (v) {
                          setState(() {
                            _isRegisterMode = v.first;
                            _authMessage = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      if (_isRegisterMode) ...[
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Họ và tên',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          validator: (v) {
                            if (_isRegisterMode &&
                                (v == null || v.trim().length < 2)) {
                              return 'Vui lòng nhập họ tên hợp lệ.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          hintText: 'user1@cinemate.vn',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) {
                          if (v == null || !v.contains('@')) {
                            return 'Email không hợp lệ.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Mật khẩu',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.length < 6) {
                            return 'Mật khẩu cần tối thiểu 6 ký tự.';
                          }
                          return null;
                        },
                      ),
                      if (_authMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: (_isError
                                    ? AppTokens.danger
                                    : AppTokens.success)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _authMessage!,
                            style: TextStyle(
                              color: _isError
                                  ? AppTokens.danger
                                  : AppTokens.success,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: controller.isLoading ? null : _submitAuth,
                          child: Text(
                            _isRegisterMode ? 'Tạo tài khoản' : 'Đăng nhập',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 1-Tap Demo RBAC
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Đăng nhập nhanh Demo (Test RBAC)',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Thử nhanh 3 vai trò chuẩn của hệ thống CineMate.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          key: const ValueKey('demo_login_user'),
                          onPressed: () => controller.quickDemoLogin('user'),
                          child: const Text('User'),
                        ),
                        OutlinedButton(
                          key: const ValueKey('demo_login_mod'),
                          onPressed: () =>
                              controller.quickDemoLogin('moderator'),
                          child: const Text('Moderator'),
                        ),
                        OutlinedButton(
                          key: const ValueKey('demo_login_admin'),
                          onPressed: () => controller.quickDemoLogin('admin'),
                          child: const Text('Admin'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Hạng thành viên CineMate & Lối tắt Vé E-Ticket
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppTokens.gold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          controller.confirmedBookingsCount >= 2
                              ? 'Hạng CineMate Gold Member'
                              : 'Hạng CineMate Star Member',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '${controller.confirmedBookingsCount * 120 + controller.watchlistMovies.length * 25} điểm',
                        style: const TextStyle(
                          color: AppTokens.gold,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('profile_my_tickets_btn'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const MyTicketsScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.qr_code_2_rounded),
                          label: Text(
                            'Vé của tôi (${controller.confirmedBookingsCount})',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          // Backend Settings Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cấu hình kết nối FastAPI Backend',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _baseUrlController,
                    decoration: const InputDecoration(
                      labelText: 'API Base URL',
                      prefixIcon: Icon(Icons.dns_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('Android Emulator (10.0.2.2)'),
                        onPressed: () =>
                            _testConnection(ApiConstants.emulatorBaseUrl),
                      ),
                      ActionChip(
                        label: const Text('Localhost (127.0.0.1)'),
                        onPressed: () =>
                            _testConnection(ApiConstants.localhostBaseUrl),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _testConnection(null),
                      icon: const Icon(Icons.wifi_tethering_rounded),
                      label: const Text('Kiểm tra kết nối (/health)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final color = switch (role) {
      'admin' => AppTokens.primary,
      'moderator' => AppTokens.aiViolet,
      _ => AppTokens.aiCyan,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _AdminStatsGrid extends StatelessWidget {
  const _AdminStatsGrid({required this.stats});

  final dynamic stats;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _StatPill(label: 'Phim', value: '${stats.totalMovies}'),
        _StatPill(label: 'Suất chiếu', value: '${stats.totalShowtimes}'),
        _StatPill(label: 'Review', value: '${stats.totalReviews}'),
        _StatPill(label: 'AI Guardrail chặn', value: '${stats.blockedChatMessages}'),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTokens.aiViolet.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
