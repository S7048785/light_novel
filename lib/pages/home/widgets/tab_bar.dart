import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/constant/book_selector.dart';
import 'package:light_novel/models/book.dart';
import 'package:light_novel/pages/home/home_controller.dart';
import 'package:light_novel/theme/theme.dart';
import 'package:styled_widget/styled_widget.dart';

import '../../detail/detail_page.dart';

class TabBarWidget extends StatefulWidget {
  const TabBarWidget({super.key});

  @override
  State<TabBarWidget> createState() => _TabBarWidgetState();
}

class _TabBarWidgetState extends State<TabBarWidget>
    with SingleTickerProviderStateMixin {
  late final TabController tabController = TabController(
    length: 3,
    vsync: this,
  );
  int tabIndex = 0;

  final controller = Get.find<HomeController>();

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  void toBookDetailPage(String bookId) {
    Get.to(() => DetailPage(), arguments: {"bookId": bookId});
  }

  Widget _buildTabBar(List<BookItemSimple> bookTabs) {
    return GridView.custom(
      scrollDirection: Axis.horizontal,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        // 👈 固定 4 行（因为 scrollDirection 是 horizontal，cross axis = vertical）
        crossAxisSpacing: 8,
        // 行与行之间的垂直间距
        mainAxisSpacing: 8,
        // 列与列之间的水平间距
        childAspectRatio: 0.5, // 宽高比：width / height（注意！方向反了）
      ),
      childrenDelegate: SliverChildBuilderDelegate(
            (context, index) {
          return [
            CachedNetworkImage(
              imageUrl: bookTabs[index].picUrl,
              httpHeaders: {
                'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
                'Referer': 'https://www.wenku8.net/',
                // 关键！wenku8 可能检查 referer
              },
              placeholder: (context, url) =>
                  CircularProgressIndicator(),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ).clipRRect(all: 5),
            const Gap(8),
            Text(
              bookTabs[index].name,
              style: TextStyle(fontSize: 16),
              maxLines: 2,
              softWrap: true, // 允许软换行（默认就是 true）
              overflow: TextOverflow.ellipsis,
            ).expanded(),
          ].toRow(
            crossAxisAlignment: CrossAxisAlignment.start,
          ).decorated().gestures(onTap: () => toBookDetailPage(bookTabs[index].id)); // 你的书籍 item 组件
        },
        childCount: bookTabs.length, // 总数量
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return [
          TabBar(
            tabAlignment: TabAlignment.start,
            isScrollable: true,
            // 移除分割线
            dividerHeight: 1,
            // 设置标签页 Indicator 的大小为标签的大小
            indicatorSize: TabBarIndicatorSize.label,
            // 设置标签页 Indicator 的颜色和圆角
            splashFactory: NoSplash.splashFactory,
            // 移除水波纹效果
            indicator: UnderlineTabIndicator(
              borderSide: BorderSide(
                width: 3,
                color: Theme.of(context).colorScheme.primary,
              ),
              borderRadius: BorderRadius.circular(15),
              // 设置左右边距，使指示器比标签短
              insets: EdgeInsets.symmetric(horizontal: 20), // 调整这个值来控制指示器长度
            ),
            controller: tabController,
            onTap: (index) {
              setState(() {
                tabIndex = index;
              });
            },
            unselectedLabelColor: Colors.grey.shade500,
            tabs: [
              Tab(
                child:
                    Text(
                          '今日热榜',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                        .scale(all: tabIndex == 0 ? 1.0 : 0.9, animate: true)
                        .animate(Duration(milliseconds: 200), Curves.ease),
              ),
              Tab(
                child:
                    Text(
                          '本月热门',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                        .scale(all: tabIndex == 1 ? 1.0 : 0.9, animate: true)
                        .animate(Duration(milliseconds: 200), Curves.ease),
              ),
              Tab(
                child:
                    Text(
                          '最受关注',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                        .scale(all: tabIndex == 2 ? 1.0 : 0.9, animate: true)
                        .animate(Duration(milliseconds: 200), Curves.ease),
              ),
            ],
          ),
          Gap(10),
          Obx(() => TabBarView(
            controller: tabController,
            children: [
              // 今日热榜
              _buildTabBar(
              controller.bookSides['today']!),
              // 本月热门
              _buildTabBar(controller.bookSides['month']!),
              // 最受关注
              _buildTabBar(controller.bookSides['recent']!),
            ],
          )).padding(horizontal: 15).expanded(flex: 1),
        ]
        .toColumn(crossAxisAlignment: CrossAxisAlignment.start)
        .constrained(height: 400)
        .padding(bottom: 15)
        .backgroundColor(Theme.of(context).colorScheme.backgroundContainerColor)
        .clipRRect(all: 10);
  }
}
