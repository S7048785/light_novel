import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/models/favorite_item.dart';
import 'package:light_novel/pages/detail/detail_page.dart';
import 'package:light_novel/services/hive_service.dart';
import 'package:styled_widget/styled_widget.dart';

class FavoriteListPage extends StatelessWidget {
  FavoriteListPage({super.key});

  final hiveService = Get.find<HiveService>();
  final currentPage = 1.obs;
  final pageSize = 10;

  int get totalPages => (hiveService.favoriteList.length / pageSize).ceil();

  List<FavoriteItem> get currentPageData {
    final start = (currentPage.value - 1) * pageSize;
    final end = start + pageSize;
    final allData = hiveService.favoriteList;
    if (start >= allData.length) return [];
    return allData.sublist(start, end.clamp(0, allData.length));
  }

  void goToPage(int page) {
    if (page >= 1 && page <= totalPages) {
      currentPage.value = page;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('书架', style: TextStyle(fontSize: 18)),
      ),
      body: Obx(() {
        final allFavorites = hiveService.favoriteList;
        if (allFavorites.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_border, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('暂无收藏', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        final pageData = currentPageData;
        if (pageData.isEmpty && currentPage.value > 1) {
          currentPage.value = totalPages;
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: pageData.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = pageData[index];
                  return _buildItem(context, item);
                },
              ),
            ),
            _buildPagination(),
          ],
        );
      }),
    );
  }

  Widget _buildPagination() {
    return Obx(() {
      final totalPages = this.totalPages;
      if (totalPages <= 1) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: Get.theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: currentPage.value > 1
                  ? () => goToPage(currentPage.value - 1)
                  : null,
              child: const Text('上一页'),
            ),
            Text(
              '${currentPage.value} / $totalPages',
              style: const TextStyle(fontSize: 14),
            ),
            TextButton(
              onPressed: currentPage.value < totalPages
                  ? () => goToPage(currentPage.value + 1)
                  : null,
              child: const Text('下一页'),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildItem(BuildContext context, FavoriteItem item) {
    return Dismissible(
      key: Key(item.bookId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        Get.find<HiveService>().removeFavorite(item.bookId);
        // 如果当前页没有数据了，回到上一页
        if (currentPageData.isEmpty && currentPage.value > 1) {
          currentPage.value--;
        }
      },
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('确认取消收藏'),
            content: const Text('确定要取消收藏这本书吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('确定', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      child: GestureDetector(
        onTap: () => Get.to(() => const DetailPage(), arguments: {'bookId': item.bookId}),
        child: Container(
          height: 140,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CachedNetworkImage(
                imageUrl: item.picUrl,
                httpHeaders: {
                  'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
                  'Referer': 'https://www.wenku8.net/',
                  // 关键！wenku8 可能检查 referer
                },
                placeholder: (context, url) =>
                    Image.asset("assets/images/book_pic.png"),
                errorWidget: (context, url, error) => Icon(Icons.error),
              ).clipRRect(all: 6),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.bookName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.author,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const Spacer(),
                    Text(
                      _formatTime(item.timestamp),
                      style:
                          TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${date.year}-${date.month}-${date.day}';
  }
}
