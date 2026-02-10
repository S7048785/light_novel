import 'package:get/get.dart';

import '../../models/book.dart';
import '../../services/parse_home.dart';
import '../login/login_page.dart';

class HomeController extends GetxController {
  var bookSides = {
    'today': <BookItemSimple>[],
    'month': <BookItemSimple>[],
    'recent': <BookItemSimple>[],
  }.obs;

  var bookCenterList = {
    'NewSeries': <BookItemSimple>[],
    'NewBook': <BookItemSimple>[],
    'weekRecommend': <BookItemSimple>[],
  }.obs;

  var bookLastUpdates = <BookItemSimple>[].obs;


  Future<void> getData() async {
      Map<String, dynamic> res = await ParseHtmlService.request();
      bookSides.value = res['sides'];
      bookCenterList.value = res['center'];
      bookLastUpdates.value = res['updates'];

  }
}