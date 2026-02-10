import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/models/favorite_item.dart';
import 'package:light_novel/pages/detail/detail_page.dart';
import 'package:light_novel/services/hive_service.dart';
import 'package:styled_widget/styled_widget.dart';

class FavoriteListPage extends StatefulWidget {
  const FavoriteListPage({super.key});

  @override
  State<FavoriteListPage> createState() => _FavoriteListPageState();
}

class _FavoriteListPageState extends State<FavoriteListPage> {
  final hiveService = Get.find<HiveService>();
  final scrollController = ScrollController();
  final items = <FavoriteItem>[].obs;
  final isLoading = false.obs;
  int _page = 0;
  final _pageSize = 20;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadMore();
    scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200 &&
        !isLoading.value &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (isLoading.value) return;
    isLoading.value = true;

    await Future.delayed(const Duration(milliseconds: 300));
    final allFavorites = hiveService.favoriteList;
    final start = _page * _pageSize;
    final end = start + _pageSize;
    final nextPage = allFavorites.sublist(
      start,
      end.clamp(0, allFavorites.length),
    );

    if (nextPage.isEmpty) {
      _hasMore = false;
    } else {
      items.addAll(nextPage);
      _page++;
    }

    isLoading.value = false;
  }

  Future<void> _deleteItem(String bookId) async {
    await hiveService.removeFavorite(bookId);
    items.removeWhere((e) => e.bookId == bookId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('书架'),
      ),
      body: Obx(() {
        if (items.isEmpty && !isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_border, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text('暂无收藏', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: items.length + (isLoading.value || _hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= items.length) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final item = items[index];
            return _buildFavoriteItem(item);
          },
        );
      }),
    );
  }

  Widget _buildFavoriteItem(FavoriteItem item) {
    return Dismissible(
      key: Key(item.bookId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => _deleteItem(item.bookId),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('确认删除'),
            content: const Text('确定要取消收藏吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('删除', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      child: GestureDetector(
        onTap: () => Get.to(() => const DetailPage(), arguments: {'bookId': item.bookId}),
        child: [
          CachedNetworkImage(
            imageUrl: item.picUrl,
            httpHeaders: {
              'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
              'Referer': 'https://www.wenku8.net/',
            },
            width: 80,
            height: 110,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: 80,
              height: 110,
              color: Colors.grey[300],
            ),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ).clipRRect(all: 8),
          Expanded(
            child: [
              Text(
                item.bookName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ).padding(bottom: 8),
              Text(
                item.author,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const Spacer(),
              Text(
                _formatTime(item.timestamp),
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ]
                .toColumn(crossAxisAlignment: CrossAxisAlignment.start)
                .padding(horizontal: 12),
          ),
        ].toRow(crossAxisAlignment: CrossAxisAlignment.start).padding(vertical: 8),
      ),
    ).card().padding(bottom: 12);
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
