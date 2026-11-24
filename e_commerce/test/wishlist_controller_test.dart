import 'dart:async';

import 'package:e_commerce/app/core/network/result.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/repository/product_repository.dart';
import 'package:e_commerce/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads and refreshes wishlist from repository updates', () async {
    final firstProduct = _product('first');
    final secondProduct = _product('second');
    final repository = _FakeProductRepository([firstProduct]);
    final controller = WishlistController(repository);

    controller.onInit();
    expect(controller.wishlist.map((product) => product.id), ['first']);

    repository.emit([firstProduct, secondProduct]);
    expect(
      controller.wishlist.map((product) => product.id),
      ['first', 'second'],
    );

    controller.onClose();
    await repository.close();
  });
}

ProductModel _product(String id) {
  return ProductModel(
    id: id,
    name: id,
    category: 'Running',
    price: 100,
    rating: 5,
    reviewCount: 0,
    imageUrl: '',
    description: '',
  );
}

class _FakeProductRepository implements ProductRepository {
  _FakeProductRepository(this._items);

  final StreamController<List<ProductModel>> _changes =
      StreamController<List<ProductModel>>.broadcast(sync: true);
  List<ProductModel> _items;

  void emit(List<ProductModel> items) {
    _items = items;
    _changes.add(items);
  }

  Future<void> close() => _changes.close();

  @override
  Future<Result<List<ProductModel>, String>> fetchProducts() {
    throw UnimplementedError();
  }

  @override
  List<ProductModel> getWishlist() => _items;

  @override
  bool isFavorite(String productId) {
    return _items.any((product) => product.id == productId);
  }

  @override
  Future<bool> toggleWishlist(ProductModel product) {
    throw UnimplementedError();
  }

  @override
  Stream<List<ProductModel>> watchWishlist() => _changes.stream;
}
