import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:light_novel/models/favorite_item.dart';
import 'package:light_novel/models/history_item.dart';

class HiveService extends GetxService {
  late Box<HistoryItem> _historyBox;
  late Box<FavoriteItem> _favoriteBox;

  // 可观察变量
  final historyList = <HistoryItem>[].obs;
  final favoriteList = <FavoriteItem>[].obs;

  Future<HiveService> init() async {
    _historyBox = await Hive.openBox<HistoryItem>('history');
    _favoriteBox = await Hive.openBox<FavoriteItem>('favorites');
    _refreshHistory();
    _refreshFavorites();
    return this;
  }

  void _refreshHistory() {
    final list = _historyBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    historyList.assignAll(list);
  }

  void _refreshFavorites() {
    final list = _favoriteBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    favoriteList.assignAll(list);
  }

  // ============ 历史记录 ============

  /// 添加浏览历史
  Future<void> addHistory(HistoryItem item) async {
    final existingIndex = _historyBox.values
        .toList()
        .indexWhere((e) => e.bookId == item.bookId);
    if (existingIndex >= 0) {
      await _historyBox.deleteAt(existingIndex);
    }
    await _historyBox.add(item);
    if (_historyBox.length > 100) {
      await _historyBox.deleteAt(0);
    }
    _refreshHistory();
  }

  /// 删除单条历史
  Future<void> deleteHistory(String bookId) async {
    final index = _historyBox.values
        .toList()
        .indexWhere((e) => e.bookId == bookId);
    if (index >= 0) {
      await _historyBox.deleteAt(index);
      _refreshHistory();
    }
  }

  /// 清空历史
  Future<void> clearHistory() async {
    await _historyBox.clear();
    _refreshHistory();
  }

  // ============ 收藏 ============

  /// 添加收藏
  Future<void> addFavorite(FavoriteItem item) async {
    final existing = _favoriteBox.get(item.bookId);
    if (existing != null) return;
    await _favoriteBox.put(item.bookId, item);
    _refreshFavorites();
  }

  /// 取消收藏
  Future<void> removeFavorite(String bookId) async {
    await _favoriteBox.delete(bookId);
    _refreshFavorites();
  }

  /// 检查是否已收藏
  bool isFavorite(String bookId) {
    return _favoriteBox.containsKey(bookId);
  }

  /// 切换收藏状态
  Future<bool> toggleFavorite(FavoriteItem item) async {
    if (isFavorite(item.bookId)) {
      await removeFavorite(item.bookId);
      return false;
    } else {
      await addFavorite(item);
      return true;
    }
  }
}
