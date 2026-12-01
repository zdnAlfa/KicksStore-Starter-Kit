import 'package:get/get.dart';
import 'package:e_commerce/app/modules/cart/bindings/cart_binding.dart';
import '../controllers/checkout_controller.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    CartBinding.ensureDependencies();

    Get.lazyPut<CheckoutController>(() => CheckoutController());
  }
}
