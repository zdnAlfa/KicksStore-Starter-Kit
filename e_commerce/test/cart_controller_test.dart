import 'package:e_commerce/app/data/local/cart_local_datasource.dart';
import 'package:e_commerce/app/data/models/cart_item_model.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/modules/cart/bindings/cart_binding.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

void main() {
  test('cart binding persists items across controller recreation', () async {
    final dataSource = _FakeCartLocalDataSource();
    final product = ProductModel(
      id: 'sneaker-1',
      name: 'Test sneaker',
      category: 'Running',
      price: 100000,
      rating: 5,
      reviewCount: 0,
      imageUrl: '',
      description: '',
    );

    Get.put<CartLocalDataSource>(dataSource);
    CartBinding.ensureDependencies();
    final firstController = Get.find<CartController>();
    await firstController.addItemAsync(product, size: '43');

    Get.reset();
    Get.put<CartLocalDataSource>(dataSource);
    CartBinding.ensureDependencies();
    final restoredController = Get.find<CartController>();

    expect(restoredController.items, hasLength(1));
    expect(restoredController.items.single.product.id, product.id);
    expect(restoredController.items.single.selectedSize, '43');
    expect(restoredController.items.single.quantity, 1);
    Get.reset();
  });
}

class _FakeCartLocalDataSource implements CartLocalDataSource {
  final Map<String, CartItemModel> _items = {};

  @override
  Future<void> clearCart() async => _items.clear();

  @override
  List<CartItemModel> getCartItems() => _items.values.toList();

  @override
  Future<void> removeCartItem(String cartItemId) async {
    _items.remove(cartItemId);
  }

  @override
  Future<void> saveCartItem(CartItemModel item) async {
    _items[item.id] = item.copyWith();
  }

  @override
  Stream<BoxEvent> watchCart() => const Stream<BoxEvent>.empty();
}
