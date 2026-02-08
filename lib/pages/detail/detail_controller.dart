import 'package:get/get.dart';

import '../../models/book.dart';
import '../../services/parse_catalogue.dart';
import '../../services/parse_detail.dart';

class DetailController extends GetxController {
  final book = BookDetail(name: '', author: '', lastChapter: '', lastUpdatedTime: '', wordCount: '', intro: '', status: '', tags: '', picUrl: ''  ).obs;
  late var catalogue = <Catalogue2>[].obs;

  // 是否正在加载数据
  final isLoading = true.obs;
  final isCatalogueLoading = true.obs;
  // 是否展开简介
  final isIntroExpanded = false.obs;
  void toggleIntroExpanded() {
    isIntroExpanded.value = !isIntroExpanded.value;
  }

  final bookId = Get.arguments['bookId'];

  Future getData() async {
    book.value = await ParseDetail.request(bookId);
    isLoading.value = false;
  }

  Future<void> getCatalogue() async {
    if (!isCatalogueLoading.value) return;
    final res = await ParseCatalogue.request(bookId);
    catalogue.value = res;
    isCatalogueLoading.value = false;
  }

  // 将字数转换为"xx.x万"格式
  String formatWordCount(String wordCountStr) {
    // 提取字符串中的数字
    RegExp regExp = RegExp(r'\d+');
    Iterable<Match> matches = regExp.allMatches(wordCountStr);

    if (matches.isEmpty) {
      return wordCountStr; // 如果没有找到数字，返回原字符串
    }

    // 获取第一个匹配的数字
    String numberStr = matches.first.group(0) ?? '';
    int wordCount = int.tryParse(numberStr) ?? 0;

    // 如果小于1万，直接返回原数字
    if (wordCount < 10000) {
      return wordCount.toString();
    }

    // 计算万位数并保留一位小数
    double tenThousand = wordCount / 10000.0;
    print('${tenThousand.toStringAsFixed(1)}万');
    return '${tenThousand.toStringAsFixed(1)}万';
  }
}