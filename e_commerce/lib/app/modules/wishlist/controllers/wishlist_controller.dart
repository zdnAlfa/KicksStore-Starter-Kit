import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/repository/product_repository.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/modules/home/controllers/home_controller.dart';

/// ViewModel untuk Manajemen Wishlist Favorit (Sesi 07: CRUD Offline Hive CE)
class WishlistController extends GetxController {
  final ProductRepository _productRepository;

  WishlistController([ProductRepository? productRepository])
      : _productRepository =
            productRepository ?? Get.find<ProductRepository>();

  final RxList<ProductModel> wishlist = <ProductModel>[].obs;
  StreamSubscription<List<ProductModel>>? _wishlistSubscription;

  @override
  void onInit() {
    super.onInit();
    _wishlistSubscription = _productRepository
        .watchWishlist()
        .listen((items) => wishlist.assignAll(items));
    loadWishlist();
  }

  /// Memuat daftar produk favorit dari Hive CE
  void loadWishlist() {
    wishlist.assignAll(_productRepository.getWishlist());
  }

  @override
  void onClose() {
    _wishlistSubscription?.cancel();
    super.onClose();
  }

  HomeController get homeController {
    if (Get.isRegistered<HomeController>()) {
      return Get.find<HomeController>();
    }
    return Get.put(HomeController());
  }

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  // Getter kompatibilitas untuk antarmuka View
  List<ProductModel> get wishlistItems => wishlist;

  int get totalCount => wishlist.length;

  int get cartCount => cartController.totalItemCount;

  /// Hapus satu produk dari wishlist (persisten ke Hive CE)
  Future<void> removeFromWishlist(String productId) async {
    final item = wishlist.firstWhereOrNull((e) => e.id == productId);
    if (item != null) {
      await _productRepository.toggleWishlist(item);
      loadWishlist();

      // Sinkronkan state HomeController jika sedang aktif
      if (Get.isRegistered<HomeController>()) {
        homeController.favoriteIds.remove(productId);
      }

      Get.snackbar(
        'Dihapus dari Wishlist',
        'Produk telah dikeluarkan dari daftar favorit.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF334155),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.favorite_border, color: Colors.white),
      );
    }
  }

  /// Pindahkan item wishlist langsung ke keranjang belanja
  Future<void> moveToCart(ProductModel product) async {
    cartController.addItem(product);
    await removeFromWishlist(product.id);
  }

  /// Kosongkan seluruh wishlist dengan dialog konfirmasi
  void clearWishlist() {
    Get.defaultDialog(
      title: 'Kosongkan Wishlist?',
      titleStyle: const TextStyle(
        color: Color(0xFFEF4444),
        fontWeight: FontWeight.bold,
      ),
      middleText:
          'Apakah Anda yakin ingin menghapus seluruh sepatu favorit dari memori penyimpanan lokal?',
      radius: 16,
      contentPadding: const EdgeInsets.all(16),
      cancel: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: Colors.grey.shade300,
          foregroundColor: Colors.grey.shade800,
        ),
        onPressed: () => Get.back(),
        child: const Text('Batal'),
      ),
      confirm: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          foregroundColor: Colors.white,
        ),
        onPressed: () async {
          // 1. Kosongkan box fisik di Hive CE
          await Hive.box<ProductModel>('wishlist_box').clear();

          // 2. Kosongkan state reaktif agar UI langsung berubah
          wishlist.clear();

          // 3. Sinkronkan HomeController jika sedang aktif
          if (Get.isRegistered<HomeController>()) {
            homeController.favoriteIds.clear();
          }

          // 4. Tutup dialog + kasih feedback
          Get.back();
          Get.snackbar(
            'Wishlist Dikosongkan',
            'Seluruh produk favorit berhasil dihapus dari penyimpanan.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF334155),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.delete_sweep, color: Colors.white),
          );
        },
        child: const Text('Hapus Semua'),
      ),
    );
  }

  /// Buka detail produk
  void openDetail(ProductModel product) {
    Get.toNamed('/detail', arguments: product.toMap());
  }
}