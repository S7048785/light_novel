import 'package:get/get.dart';

class MyController extends GetxController {
  
  final isDarkMode = Get.isDarkMode.obs;
  
  void toggleThemeMode() {
    isDarkMode.value = !isDarkMode.value;
  }
}