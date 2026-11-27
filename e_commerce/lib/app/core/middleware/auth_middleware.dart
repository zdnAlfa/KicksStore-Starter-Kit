

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class AuthMiddleware extends GetMiddleware {
  final AuthService? _authService;

  AuthMiddleware({AuthService? authService}) : _authService = authService;

  AuthService get auth {
    if (_authService != null) return _authService;
    return AuthService.to;
  }

  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!auth.isLoggedIn.value) {
      // Simpan rute tujuan agar user bisa dikembalikan setelah login
      auth.redirectRoute = route;

      // CRITICAL FIX: HAPUS Get.snackbar dari sini!
      // Memanggil UI overlay di fase redirect bikin engine Flutter crash dan layar ngeblank.
      // Pindahkan logika notifikasi ke halaman Login jika diperlukan.

      return const RouteSettings(name: Routes.LOGIN);
    }
    return null;
  }
}