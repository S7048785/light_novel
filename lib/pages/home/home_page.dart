import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/models/book.dart';
import 'package:light_novel/pages/home/home_controller.dart';
import 'package:light_novel/pages/home/widgets/header_delegate.dart';
import 'package:light_novel/pages/home/widgets/tab_bar.dart';
import 'package:light_novel/theme/theme.dart';
import 'package:styled_widget/styled_widget.dart';

import '../detail/detail_page.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});


  void toBookDetailPage(String bookId) {
    Get.to(() => DetailPage(), arguments: {"bookId": bookId});
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
            delegate: _buildHeader(colorScheme),
            pinned: true
        ),
        const SliverToBoxAdapter(
          child: Gap(16),
        ),
        // 标签栏
        SliverToBoxAdapter(
          child: TabBarWidget(),
        ),
        const SliverToBoxAdapter(
          child: Gap(16),
        ),
        // 列表
        SliverToBoxAdapter(
          child: Obx(() => _buildCenterList(context, "2026年新番来袭，原作抢先看", controller.bookCenterList["NewSeries"]!)),
        ),
        const SliverToBoxAdapter(
          child: Gap(16),
        ),
        SliverToBoxAdapter(
          child: Obx(() => _buildCenterList(context, "新书风云榜", controller.bookCenterList["NewBook"]!)),
        ),
        const SliverToBoxAdapter(
          child: Gap(16),
        ),
        SliverToBoxAdapter(
          child: Obx(() => _buildCenterList(context, "本周会员推荐榜", controller.bookCenterList["WeekRecommend"]!)),
        ),
        const SliverToBoxAdapter(
          child: Gap(16),
        ),
        SliverToBoxAdapter(
          child: _buildBottomUpdated(context),
        )
      ],
    ).marginSymmetric(horizontal: 16, vertical: 8);
  }

  /// 构建头部
  MyHeaderDelegate _buildHeader(ColorScheme colorScheme) {
    return MyHeaderDelegate(
      child:
      [
        [
          Text(
            "欢迎回来",
            style: TextStyle(fontSize: 14, color: colorScheme.primary),
          ),
          Text(
            "轻小说",
            style: TextStyle( fontSize: 28),
          ),
        ].toColumn(crossAxisAlignment: CrossAxisAlignment.start),
        Spacer(),
        [
          [
            Icon(Icons.search),
            Text(
              "搜索",
            ),
          ]
              .toColumn(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
          )
              .gestures(onTap: () {}),
          const Gap(24),
          [
            Icon(Icons.menu),
            Text(
              "分类",
            ),
          ]
              .toColumn(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
          )
              .gestures(onTap: () {}),
        ].toRow()
      ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
          .backgroundColor(colorScheme.surface),
    );
  }

  Widget _buildCenterList(BuildContext context, String title, List<BookItemSimple> books) {
    return [
      Text(title, style: TextStyle(fontSize: 18)),
      const Gap(8),
      ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var item in books)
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
              ).constrained(width: 120, height: 140),
              Text(item.name, maxLines: 2,
                  softWrap: true, // 允许软换行（默认就是 true）
                  overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall).paddingSymmetric(horizontal: 8),
            ].toColumn(separator: Gap(8)).constrained(width: 110).gestures(onTap: () => toBookDetailPage(item.id))
        ],
      ).flexible()
    ].toColumn(crossAxisAlignment: CrossAxisAlignment.start)
        .constrained(height: 230)
        .padding(horizontal: 12,vertical: 8)
        .backgroundColor(Theme.of(context).colorScheme.backgroundContainerColor)
        .clipRRect(all: 10);
  }

  Widget _buildBottomUpdated(BuildContext context) {
    return [
      [
        Text("最近更新", style: TextStyle(fontSize: 18)),
        [Text("更多"), Icon(Icons.chevron_right, color: Colors.grey.shade600)].toRow().gestures(onTap: () {})
      ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween),
      const Gap(8),

      Obx(() => Column(
        spacing: 16,
        children: [
          for (var item in controller.bookLastUpdates)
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
                    CircularProgressIndicator(),
                errorWidget: (context, url, error) => Icon(Icons.error),
              ).constrained(width: 70, height: 100).clipRRect(all: 10),
              const Gap(8),
              [
                Text(
                    item.name,
                    maxLines: 2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 18)),
                const Gap(8),
                Text(item.lastChapterName ?? "", maxLines: 1, overflow: TextOverflow.ellipsis),
              ].toColumn(crossAxisAlignment: CrossAxisAlignment.start)
                  .expanded()
            ].toRow(crossAxisAlignment: CrossAxisAlignment.start).decorated().gestures(onTap: () => toBookDetailPage(item.id))
        ],
      )).scrollable(scrollDirection: Axis.vertical)
    ].toColumn().padding(horizontal: 16,vertical: 12)
        .backgroundColor(Theme.of(context).colorScheme.backgroundContainerColor)
        .clipRRect(all: 10);
  }

}
