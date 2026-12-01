import 'package:get/get.dart';

import 'package:e_commerce/app/data/local/cart_local_datasource.dart';
import '../controllers/cart_controller.dart';

/// Binding Modul Keranjang Belanja (Sesi 03 & 08: Dependency Injection)
class CartBinding extends Bindings {
  @override
  void dependencies() {
    ensureDependencies();
  }

  static void ensureDependencies() {
    // 1. Daftarkan DataSource lokal jika belum ada di GetX pool
    if (!Get.isRegistered<CartLocalDataSource>()) {
      Get.lazyPut<CartLocalDataSource>(
        () => CartLocalDataSourceImpl(),
        fenix: true,
      );
    }
    // 2. Suntikkan CartLocalDataSource ke dalam CartController
    if (!Get.isRegistered<CartController>()) {
      Get.lazyPut<CartController>(
        () => CartController(localDataSource: Get.find<CartLocalDataSource>()),
        fenix: true,
      );
    }
  }
}
