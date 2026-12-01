import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/modules/cart/views/cart_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('unauthenticated checkout shows a notice and stays in cart', (
    tester,
  ) async {
    final cartController = CartController();
    Get.put<CartController>(cartController);
    Get.put<AuthService>(AuthService());

    await tester.pumpWidget(_app());
    await tester.tap(find.text('Checkout Sekarang'));
    await tester.pump();

    expect(find.text('Login Diperlukan'), findsOneWidget);
    expect(find.text('Keranjang Belanja'), findsOneWidget);
    expect(cartController.items, isNotEmpty);

    Get.closeCurrentSnackbar();
    await tester.pumpAndSettle();
  });

  testWidgets('authenticated checkout opens the checkout route', (
    tester,
  ) async {
    final authService = AuthService()..isLoggedIn.value = true;
    Get.put<CartController>(CartController());
    Get.put<AuthService>(authService);

    await tester.pumpWidget(_app());
    await tester.tap(find.text('Checkout Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Checkout screen'), findsOneWidget);
  });
}

GetMaterialApp _app() {
  return GetMaterialApp(
    home: const CartView(),
    getPages: [
      GetPage(
        name: '/checkout',
        page: () => const Scaffold(body: Text('Checkout screen')),
      ),
    ],
  );
}
