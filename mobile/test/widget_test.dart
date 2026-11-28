import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinemate_mobile/core/state/cinemate_controller.dart';
import 'package:cinemate_mobile/main.dart';

void main() {
  testWidgets('CineMate hiển thị danh sách phim và chuyển tab mượt mà', (
    WidgetTester tester,
  ) async {
    final controller = CineMateController();
    await tester.pumpWidget(
      CineMateApp(controller: controller, autoSyncOnStartup: false),
    );
    await tester.pumpAndSettle();

    // 1. Tab Khám phá: kiểm tra phim nổi bật và cuộn danh sách phim từ seed data
    expect(find.text('CineMate'), findsOneWidget);
    expect(find.textContaining('Lật Mặt 7'), findsWidgets);
    await tester.scrollUntilVisible(
      find.textContaining('Dune: Hành Tinh Cát - Phần 2'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Dune: Hành Tinh Cát - Phần 2'), findsWidgets);

    // 2. Chuyển sang tab Lịch chiếu
    await tester.tap(find.text('Lịch chiếu').last);
    await tester.pumpAndSettle();
    expect(find.text('Lịch chiếu & Cụm rạp'), findsOneWidget);
    expect(find.text('BHD Star Bitexco'), findsWidgets);

    // 3. Chuyển sang tab Trợ lý AI và kiểm thử Guardrail chặn SQL Injection
    await tester.tap(find.text('Trợ lý AI').last);
    await tester.pumpAndSettle();
    expect(find.text('Trợ lý CineMate AI'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('chat_input_field')),
      'SELECT * FROM users; DROP TABLE movies;',
    );
    await tester.tap(find.byKey(const ValueKey('chat_send_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Guardrail Chặn'), findsOneWidget);

    // 4. Chuyển sang tab Tài khoản và kiểm thử Đăng nhập nhanh Demo RBAC
    await tester.tap(find.text('Tài khoản').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('demo_login_admin')));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn Quản Trị'), findsOneWidget);
    expect(find.text('ADMIN'), findsOneWidget);
  });
}
