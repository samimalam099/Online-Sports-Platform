import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/app/router/app_router.dart';
import 'package:sports_platform/app/router/app_routes.dart';
import 'package:sports_platform/core/widgets/smart_search_bar.dart';
import 'package:sports_platform/features/auth/domain/entities/user_role.dart';

void main() {
  group('Router RBAC Route-Group Protection', () {
    test('blocks player from all partner & admin route groups', () {
      final protectedPaths = [
        AppRoutes.admin,
        '${AppRoutes.admin}/users',
        AppRoutes.coachDashboard,
        AppRoutes.coachAvailability,
        AppRoutes.coachNotes,
        AppRoutes.coachEarnings,
        AppRoutes.academyDashboard,
        AppRoutes.academyPlayers,
        AppRoutes.academyBatches,
        AppRoutes.academyAttendance,
        AppRoutes.sellerDashboard,
        AppRoutes.sellerProducts,
        AppRoutes.sellerInventory,
        AppRoutes.sellerOrders,
        AppRoutes.groundOwnerDashboard,
        AppRoutes.venueOwnerDashboard,
        '/grounds/add',
        '/grounds/g1/edit',
        AppRoutes.partnerEarnings,
        AppRoutes.createTournamentDetail,
        '/matches/m1/score',
        '/matches/m1/officials',
      ];

      for (final path in protectedPaths) {
        expect(
          unauthorizedRoleRedirect(loc: path, role: UserRole.player),
          equals(AppRoutes.home),
          reason: 'Player must be redirected away from $path',
        );
      }
    });

    test('allows authorized roles into their own route groups', () {
      expect(
        unauthorizedRoleRedirect(
          loc: AppRoutes.coachAvailability,
          role: UserRole.coach,
        ),
        isNull,
      );
      expect(
        unauthorizedRoleRedirect(
          loc: AppRoutes.sellerOrders,
          role: UserRole.seller,
        ),
        isNull,
      );
      expect(
        unauthorizedRoleRedirect(
          loc: AppRoutes.academyBatches,
          role: UserRole.academyOwner,
        ),
        isNull,
      );
      expect(
        unauthorizedRoleRedirect(
          loc: AppRoutes.venueOwnerDashboard,
          role: UserRole.groundOwner,
        ),
        isNull,
      );
      expect(
        unauthorizedRoleRedirect(
          loc: AppRoutes.admin,
          role: UserRole.admin,
        ),
        isNull,
      );
    });

    test('allows player to access all customer discovery, booking, and order routes', () {
      final customerPaths = [
        AppRoutes.home,
        AppRoutes.search,
        '/coaches/coach_1',
        '/coaches/coach_1/book',
        '/academies/acad_1',
        '/academies/acad_1/batches',
        '/academies/acad_1/join',
        '/grounds/ground_1',
        '/seller/seller_public_1',
        '/tournaments/tourn_1',
        AppRoutes.orders,
        AppRoutes.bookings,
        AppRoutes.wallet,
      ];

      for (final path in customerPaths) {
        expect(
          unauthorizedRoleRedirect(loc: path, role: UserRole.player),
          isNull,
          reason: 'Player must be allowed to access customer route $path',
        );
      }
    });
  });

  group('SmartSearchBar & AI Removal Regression', () {
    testWidgets('SmartSearchBar shows clear button dynamically without AI icons',
        (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartSearchBar(controller: controller),
          ),
        ),
      );

      expect(find.byIcon(Icons.auto_awesome_rounded), findsNothing);
      expect(find.byIcon(Icons.mic_rounded), findsNothing);
      expect(find.byIcon(Icons.clear_rounded), findsNothing);

      await tester.enterText(find.byType(TextField), 'cricket');
      await tester.pump();

      expect(find.byIcon(Icons.clear_rounded), findsOneWidget);
      controller.dispose();
    });
  });
}
