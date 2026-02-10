import 'package:get/get.dart';

import '../../models/book.dart';
import '../../models/favorite_item.dart';
import '../../models/history_item.dart';
import '../../services/hive_service.dart';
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

  // 是否已收藏
  final isFavorite = false.obs;

  final bookId = Get.arguments['bookId'];
  final hiveService = Get.find<HiveService>();

  Future getData() async {
    book.value = await ParseDetail.request(bookId);
    isLoading.value = false;

    // 检查是否已收藏
    isFavorite.value = hiveService.isFavorite(bookId);


  }

  Future<void> addToHistory(String chapterName) async {
    final historyItem = HistoryItem(
      bookId: bookId,
      bookName: book.value.name,
      picUrl: book.value.picUrl,
      lastChapterName: chapterName,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    await hiveService.addHistory(historyItem);
  }

  // 切换收藏
  Future<void> toggleFavorite() async {
    final favoriteItem = FavoriteItem(
      bookId: bookId,
      bookName: book.value.name,
      author: book.value.author,
      picUrl: book.value.picUrl,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    final result = await hiveService.toggleFavorite(favoriteItem);
    isFavorite.value = result;
    print("asdasd");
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