import 'package:flutter/material.dart';

import 'core/state/cinemate_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_profile_screen.dart';
import 'features/chatbot/chatbot_screen.dart';
import 'features/movies/movies_home_screen.dart';
import 'features/news/news_community_screen.dart';
import 'features/showtimes/showtimes_screen.dart';

void main() {
  runApp(const CineMateApp());
}

/// Ứng dụng CineMate Mobile App chuẩn Design System `ui-ux-pro-max`.
class CineMateApp extends StatefulWidget {
  const CineMateApp({
    super.key,
    this.controller,
    this.autoSyncOnStartup = true,
  });

  final CineMateController? controller;
  final bool autoSyncOnStartup;

  @override
  State<CineMateApp> createState() => _CineMateAppState();
}

class _CineMateAppState extends State<CineMateApp> {
  late final CineMateController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        CineMateController(useDemoSeed: !widget.autoSyncOnStartup);
    if (widget.autoSyncOnStartup) {
      _controller.refreshFromBackend();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CineMateScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'CineMate',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightCinemaTheme,
            darkTheme: AppTheme.darkCinemaTheme,
            themeMode: _controller.themeMode,
            home: const MainShellScreen(),
          );
        },
      ),
    );
  }
}

/// Khung điều hướng chính 5 Tab (Material 3 NavigationBar).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  String? _pendingAiPrompt;

  void _openChatbotWithPrompt(String? prompt) {
    setState(() {
      _pendingAiPrompt = prompt;
      _currentIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final watchlistCount = controller.watchlistMovies.length;

    final screens = <Widget>[
      MoviesHomeScreen(
        onNavigateToChatbot: _openChatbotWithPrompt,
        onNavigateToShowtimes: () => setState(() => _currentIndex = 1),
      ),
      ShowtimesScreen(
        onAskAiWithPrompt: (prompt) => _openChatbotWithPrompt(prompt),
      ),
      ChatbotScreen(
        initialPrompt: _pendingAiPrompt,
        onConsumedInitialPrompt: () {
          if (_pendingAiPrompt != null) {
            setState(() => _pendingAiPrompt = null);
          }
        },
      ),
      NewsCommunityScreen(
        onAskAiAboutMovie: (prompt) => _openChatbotWithPrompt(prompt),
        onExploreMovies: () => setState(() => _currentIndex = 0),
      ),
      const AuthProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.movie_filter_outlined),
            selectedIcon: Icon(Icons.movie_filter_rounded),
            label: 'Khám phá',
          ),
          const NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule_rounded),
            label: 'Lịch chiếu',
          ),
          const NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Trợ lý AI',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: watchlistCount > 0,
              label: Text('$watchlistCount'),
              child: const Icon(Icons.newspaper_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: watchlistCount > 0,
              label: Text('$watchlistCount'),
              child: const Icon(Icons.newspaper_rounded),
            ),
            label: 'Cộng đồng',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Tài khoản',
          ),
        ],
      ),
    );
  }
}
