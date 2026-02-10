import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/models/history_item.dart';
import 'package:light_novel/pages/detail/detail_page.dart';
import 'package:light_novel/services/hive_service.dart';
import 'package:styled_widget/styled_widget.dart';

class HistoryListPage extends StatelessWidget {
  const HistoryListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('历史浏览', style: TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () async {
              showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('确认清空'),
                  content: const Text('确定要清空所有浏览记录吗？'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('取消'),
                    ),
                    TextButton(
                      onPressed: () {
                        Get.find<HiveService>().clearHistory();
                        Navigator.pop(context, true);
                      },
                      child: const Text(
                        '清空',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ).then((value) {
                if (value == true) {
                  Get.find<HiveService>().clearHistory();
                }
              });
            },
            child: const Text('清空'),
          ),
        ],
      ),
      body: Obx(() {
        final hiveService = Get.find<HiveService>();
        final allHistory = hiveService.historyList;
        if (allHistory.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('暂无浏览记录', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: allHistory.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = allHistory[index];
            return _buildItem(context, item);
          },
        );
      }),
    );
  }

  Widget _buildItem(BuildContext context, HistoryItem item) {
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
        Get.find<HiveService>().deleteHistory(item.bookId);
      },
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('确认删除', style: TextStyle(fontSize: 18)),
            content: const Text('确定要删除这条浏览记录吗？'),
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
        onTap: () => Get.to(
          () => const DetailPage(),
          arguments: {'bookId': item.bookId},
        ),
        child:
            [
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
                  [
                        Text(
                          item.bookName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Gap(6),
                        if (item.lastChapterName.isNotEmpty)
                          Text(
                            item.lastChapterName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        const Spacer(),
                        Text(
                          _formatTime(item.timestamp),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ]
                      .toColumn(crossAxisAlignment: CrossAxisAlignment.start)
                      .expanded(),
                ]
                .toRow(crossAxisAlignment: CrossAxisAlignment.start)
                .decorated(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                )
                .constrained(height: 140)
                .padding(all: 8),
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
