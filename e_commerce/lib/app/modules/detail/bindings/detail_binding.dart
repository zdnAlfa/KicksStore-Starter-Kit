import 'package:get/get.dart';
import 'package:e_commerce/app/modules/cart/bindings/cart_binding.dart';
import '../controllers/detail_controller.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailController>(() => DetailController());

    CartBinding.ensureDependencies();
  }
}
