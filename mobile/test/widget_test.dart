import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinemate_mobile/core/state/cinemate_controller.dart';
import 'package:cinemate_mobile/main.dart';

void main() {
  testWidgets(
    'CineMate Moveek luồng đầy đủ: Khám phá, Lịch chiếu, Đặt vé QR, Cộng đồng & AI',
    (WidgetTester tester) async {
      final controller = CineMateController();
      await tester.pumpWidget(
        CineMateApp(controller: controller, autoSyncOnStartup: false),
      );
      await tester.pumpAndSettle();

      // 1. Tab Khám phá: kiểm tra phim nổi bật, % hài lòng và cuộn danh sách phim
      expect(find.text('CineMate'), findsOneWidget);
      expect(find.textContaining('Lật Mặt 7'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('movie_item_1')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('movie_item_1')), findsOneWidget);
      expect(find.textContaining('% hài lòng'), findsWidgets);

      // 2. Tab Lịch chiếu -> chọn suất chiếu -> SeatSelectionScreen -> CheckoutScreen -> E-Ticket QR
      await tester.tap(find.text('Lịch chiếu').last);
      await tester.pumpAndSettle();
      expect(find.text('Lịch chiếu & Cụm rạp'), findsOneWidget);
      expect(find.text('BHD Star Bitexco'), findsWidgets);

      await tester.ensureVisible(find.byKey(const ValueKey('showtime_row_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('showtime_row_1')));
      await tester.pumpAndSettle();

      // Bước 1: Chọn ghế VIP F1, F2 và thêm Combo Solo
      expect(find.textContaining('MÀN HÌNH'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('seat_F1')));
      await tester.tap(find.byKey(const ValueKey('seat_F1')));
      await tester.ensureVisible(find.byKey(const ValueKey('seat_F2')));
      await tester.tap(find.byKey(const ValueKey('seat_F2')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('combo_plus_combo_solo')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('combo_plus_combo_solo')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('proceed_checkout_btn')));
      await tester.pumpAndSettle();

      // Bước 2: Áp voucher CINEMATE20 và xác nhận thanh toán
      await tester.ensureVisible(
        find.byKey(const ValueKey('voucher_chip_CINEMATE20')),
      );
      await tester.tap(find.byKey(const ValueKey('voucher_chip_CINEMATE20')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm_booking_btn')));
      await tester.pumpAndSettle();

      // Bước 3: Xác minh vé điện tử E-Ticket QR
      expect(find.text('CINEMATE E-TICKET'), findsOneWidget);
      expect(find.textContaining('CM-'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('cancel_booking_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('cancel_booking_btn')), findsOneWidget);

      // Quay lại shell chính
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // 3. Tab Cộng đồng (Tin tức & Ưu đãi + Watchlist)
      await tester.tap(find.text('Cộng đồng').last);
      await tester.pumpAndSettle();
      expect(find.text('Tin tức & Khuyến mãi'), findsOneWidget);
      expect(find.textContaining('CINEMATE20'), findsWidgets);

      // 4. Tab Trợ lý AI và kiểm thử Guardrail chặn SQL Injection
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

      // 5. Tab Tài khoản và kiểm thử Đăng nhập nhanh Demo RBAC + Vé của tôi
      await tester.tap(find.text('Tài khoản').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('demo_login_admin')));
      await tester.pumpAndSettle();
      expect(find.text('Nguyễn Quản Trị'), findsOneWidget);
      expect(find.text('ADMIN'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_my_tickets_btn')),
      );
      expect(
        find.byKey(const ValueKey('profile_my_tickets_btn')),
        findsOneWidget,
      );
    },
  );
}
