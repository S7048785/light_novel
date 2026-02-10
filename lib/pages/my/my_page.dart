import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/models/favorite_item.dart';
import 'package:light_novel/models/history_item.dart';
import 'package:light_novel/pages/detail/detail_page.dart';
import 'package:light_novel/pages/my/favorite_list_page.dart';
import 'package:light_novel/pages/my/history_list_page.dart';
import 'package:light_novel/pages/my/my_controller.dart';
import 'package:light_novel/services/hive_service.dart';
import 'package:light_novel/theme/theme.dart';
import 'package:styled_widget/styled_widget.dart';

class MyPage extends StatefulWidget {
  const MyPage({super.key});

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> with SingleTickerProviderStateMixin {
  final hiveService = Get.find<HiveService>();

  final controller = Get.put(MyController());

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: [
        _buildHeader(),
        [
          // 历史浏览
          [
                [
                  [
                    Icon(Icons.history),
                    const Gap(8),
                    Text("历史浏览", style: TextStyle(fontSize: 18)),
                  ].toRow(),
                  Icon(Icons.chevron_right),
                ]
                    .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
                    .padding(all: 4)
                    .decorated()
                    .gestures(onTap: () => Get.to(() => const HistoryListPage())),
                const Gap(8),
                _buildHistoryPreview().padding(horizontal: 8),
              ]
              .toColumn()
              .padding(all: 8)
              .decorated(
                color: Get.theme.colorScheme.backgroundContainerColor,
                borderRadius: BorderRadius.circular(8),
              ),
          const Gap(32),
          // 书架
          [
            [
              [
                Icon(Icons.star, color: Colors.amber, size: 24),
                const Gap(8),
                Text("书架", style: TextStyle(fontSize: 18)),
              ].toRow(),
              Icon(Icons.chevron_right),
            ]
                .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
                .padding(all: 4)
                .decorated()
                .gestures(onTap: () => Get.to(() => const FavoriteListPage())),
            const Gap(8),
            _buildFavoritePreview().padding(horizontal: 8),
          ].toColumn().padding(all: 8)
              .decorated(
            color: Get.theme.colorScheme.backgroundContainerColor,
            borderRadius: BorderRadius.circular(8),
          ),
        ].toColumn(),
        const Gap(32),
        [
          Text("切换主题"),
          Obx(
            () => Switch(
              value: controller.isDarkMode.value,
              onChanged: (value) {
                controller.isDarkMode.value = value;
                AdaptiveTheme.of(context).toggleThemeMode(useSystem: false);
              },
            ),
          ),
        ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween),
      ].toColumn().marginSymmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildHeader() {
    return [
      Text(
        '我的',
        style: Theme.of(context).textTheme.headlineMedium,
      ).padding(vertical: 16),
    ].toRow(crossAxisAlignment: CrossAxisAlignment.center);
  }

  /// 显示前10条历史记录
  Widget _buildHistoryPreview() {
    return Obx(() {
      final historyList = hiveService.historyList.take(10).toList();
      if (historyList.isEmpty) {
        return _buildEmptyPlaceholder('暂无浏览记录');
      }
      return SizedBox(
        height: 180,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: historyList.length,
          itemBuilder: (context, index) {
            final item = historyList[index];
            return _buildBookCard(
              bookId: item.bookId,
              name: item.bookName,
              picUrl: item.picUrl,
              author: item.lastChapterName,
              margin: index == 0 ? EdgeInsets.zero : EdgeInsets.only(left: 12),
            );
          },
        ),
      );
    });
  }

  /// 显示前10条收藏
  Widget _buildFavoritePreview() {
    return Obx(() {
      final favoriteList = hiveService.favoriteList.take(10).toList();
      if (favoriteList.isEmpty) {
        return _buildEmptyPlaceholder('暂无收藏');
      }
      return SizedBox(
        height: 180,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: favoriteList.length,
          itemBuilder: (context, index) {
            final item = favoriteList[index];
            return _buildBookCard(
              bookId: item.bookId,
              name: item.bookName,
              picUrl: item.picUrl,
              author: item.author,
              margin: index == 0 ? EdgeInsets.zero : EdgeInsets.only(left: 12),
            );
          },
        ),
      );
    });
  }

  Widget _buildEmptyPlaceholder(String text) {
    return SizedBox(
      height: 120,
      child: Center(
        child: Text(text, style: TextStyle(color: Colors.grey)),
      ),
    );
  }

  Widget _buildBookCard({
    required String bookId,
    required String name,
    required String picUrl,
    String? author,
    EdgeInsets? margin,
  }) {
    return GestureDetector(
      onTap: () => Get.to(() => DetailPage(), arguments: {'bookId': bookId}),
      child: Container(
        width: 100,
        margin: margin ?? EdgeInsets.only(left: 12),
        child: [
          CachedNetworkImage(
            imageUrl: picUrl,
            httpHeaders: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
              'Referer': 'https://www.wenku8.net/',
            },
            width: 120,
            height: 140,
            fit: BoxFit.cover,
            placeholder: (context, url) =>
                Container(width: 120, height: 140, color: Colors.grey[300]),
            errorWidget: (context, url, error) => Icon(Icons.error),
          ).clipRRect(topLeft: 8, topRight: 8),

          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ].toColumn(crossAxisAlignment: CrossAxisAlignment.start),
      ),
    );
  }
}
