
import 'package:get/get.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import '../controllers/checkout_controller.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    
    if (!Get.isRegistered<CartController>()) {
      Get.lazyPut<CartController>(
        () => CartController(),
        fenix: true,
      );
    }
    
    Get.lazyPut<CheckoutController>(
      () => CheckoutController(),
    );
  }
}