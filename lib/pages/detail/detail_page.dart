import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/pages/detail/detail_controller.dart';
import 'package:light_novel/pages/read/read_page.dart';
import 'package:light_novel/services/parse_catalogue.dart';
import 'package:light_novel/services/parse_detail.dart';
import 'package:light_novel/theme/theme.dart';
import 'package:styled_widget/styled_widget.dart';

import '../../models/book.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final controller = Get.put(DetailController());

  // 是否正在加载数据
  bool isLoading = true;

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
    return '${tenThousand.toStringAsFixed(1)}万';
  }

  @override
  void initState() {
    super.initState();
    getData(controller.getData);
  }

  Future<void> getData(Future<dynamic> Function() getData) async {
    await getData();

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }
    return Scaffold(
      body: [
        Positioned.fill(
          child: Get.isDarkMode
              ? Image.asset(
                  'assets/images/book_deatil_background_dark.jpg',
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Image.asset(
                  'assets/images/book_deatil_background.jpg',
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),

        Positioned.fill(
          child: Obx(() {
            return [
                  _buildHeader(controller.book.value),
                  const Gap(16),
                  [
                        const Gap(8),
                        Text(controller.book.value.tags),
                        const Gap(8),
                        _buildIntro(controller.book.value),
                        Divider(),
                        [
                              Text(
                                "打开目录",
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              [
                                    [
                                      Text(
                                        controller.book.value.lastChapter,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                      ).constrained(width: 300),
                                      Text(
                                        controller.book.value.lastUpdatedTime,
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ].toColumn(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                    ),
                                    Icon(Icons.keyboard_arrow_up),
                                  ]
                                  .toRow(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                  )
                                  .expanded(),
                            ]
                            .toRow(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            )
                            .ripple()
                            .gestures(onTap: showCatalogue),
                        Divider(),
                      ]
                      .toColumn(crossAxisAlignment: CrossAxisAlignment.start)
                      .scrollable()
                      .padding(horizontal: 16, vertical: 16)
                      .decorated(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(40),
                        ),
                        color: Theme.of(
                          context,
                        ).colorScheme.backgroundContainerColor,
                      )
                      .expanded(),
                ]
                .toColumn(crossAxisAlignment: CrossAxisAlignment.center)
                .padding(top: 60);
          }),
        ),

        Positioned(
          top: 16,
          child: [
            IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Get.back();
              },
            ),
          ].toRow(),
        ),
      ].toStack(),
    );
  }

  Widget _buildHeader(BookDetail book) {
    return [
          CachedNetworkImage(
            imageUrl: book.picUrl,
            httpHeaders: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
              'Referer': 'https://www.wenku8.net/',
              // 关键！wenku8 可能检查 referer
            },
            placeholder: (context, url) => CircularProgressIndicator(),
            errorWidget: (context, url, error) => Icon(Icons.error),
          ).constrained(width: 150, height: 180).clipRRect(all: 15),
          [
                Text(
                  book.name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ).fontSize(20).fontWeight(FontWeight.bold),
                Spacer(),
                [
                  Text(book.author),
                  Text(book.status),
                  Text("全文字数：${formatWordCount(book.wordCount)}"),
                ].toColumn(crossAxisAlignment: CrossAxisAlignment.start),
              ]
              .toColumn(crossAxisAlignment: CrossAxisAlignment.start)
              .padding(vertical: 8)
              .expanded(),
        ]
        .toRow(crossAxisAlignment: CrossAxisAlignment.start)
        .padding(horizontal: 14)
        .constrained(height: 180, width: double.infinity);
  }

  Widget _buildIntro(BookDetail book) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textStyle = DefaultTextStyle.of(context).style;
        final textSpan = TextSpan(text: book.intro, style: textStyle);
        final textPainter = TextPainter(
          text: textSpan,
          maxLines: 4,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        // 判断文本是否溢出
        final isTextOverflowed = textPainter.didExceedMaxLines;

        return Obx(() {
          return GestureDetector(
            onTap: isTextOverflowed
                ? () {
                    controller.toggleIntroExpanded();
                  }
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  controller.book.value.intro,
                  maxLines:
                      controller.isIntroExpanded.value || !isTextOverflowed
                      ? null
                      : 4,
                  overflow: TextOverflow.clip,
                ),
                if (isTextOverflowed && !controller.isIntroExpanded.value)
                  const Text('更多', style: TextStyle(color: Colors.blue)),
                if (controller.isIntroExpanded.value)
                  const Text('收起', style: TextStyle(color: Colors.blue)),
              ],
            ),
          );
        });
      },
    );
  }

  void showCatalogue() {
    controller.getCatalogue();

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.backgroundContainerColor,
      isScrollControlled: true,
      builder: (context) {
        return Obx(() {
          if (controller.isCatalogueLoading.value) {
            return Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              // 标题栏
              [
                    Text("目录", style: TextStyle(fontSize: 18)),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ]
                  .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
                  .padding(horizontal: 16, vertical: 6),
              // 章节列表
              ListView.builder(
                    itemCount: controller.catalogue.length,
                    itemBuilder: (context, index) {
                      final catalogue = controller.catalogue[index];
                      if (catalogue.chapterId == null) {
                        return Text(
                              catalogue.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            )
                            .constrained(width: double.infinity)
                            .padding(top: 12, bottom: 8)
                            .backgroundColor(
                              Theme.of(
                                context,
                              ).colorScheme.primary.withAlpha(0x3F),
                            );
                      }
                      return ListTile(
                        // 紧凑模式
                        dense: true,
                        title: Text(
                          catalogue.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16),
                        ),
                        onTap: () {
                          // TODO: 跳转到章节阅读
                          Navigator.pop(context);
                          Get.to(
                            () => ReadPage(),
                            arguments: {
                              'bookId': controller.bookId,
                              'chapterId': catalogue.chapterId,
                            },
                          );
                        },
                      );
                      // return [
                      //
                      //   // 卷名
                      //   // Text(
                      //   //       catalogue.name,
                      //   //       style: TextStyle(
                      //   //         fontSize: 16,
                      //   //         fontWeight: FontWeight.bold,
                      //   //       ),
                      //   //       textAlign: TextAlign.center,
                      //   //     )
                      //   //     .constrained(width: double.infinity)
                      //   //     .padding(top: 12, bottom: 8)
                      //   //     .backgroundColor(
                      //   //       Theme.of(context).colorScheme.primary.withAlpha(0x3F),
                      //   //     ),
                      //   // 该卷下的所有章节
                      //   // ...catalogue.map(
                      //   //   (chapter) => ListTile(
                      //   //     // 紧凑模式
                      //   //     dense: true,
                      //   //     title: Text(
                      //   //       chapter.name,
                      //   //       maxLines: 1,
                      //   //       overflow: TextOverflow.ellipsis,
                      //   //       style: TextStyle(fontSize: 16),
                      //   //     ),
                      //   //     onTap: () {
                      //   //       // TODO: 跳转到章节阅读
                      //   //       Navigator.pop(context);
                      //   //       Get.to(() => ReadPage(), arguments: {
                      //   //         'bookId': controller.bookId,
                      //   //         'chapterId': chapter.chapterId,
                      //   //       });
                      //   //     },
                      //   //   ),
                      //   // ),
                      //   Divider(height: 1),
                      // ].toColumn(crossAxisAlignment: CrossAxisAlignment.center);
                    },
                  )
                  // 滚动条
                  .parent(({required Widget child}) => Scrollbar(child: child))
                  .paddingOnly(bottom: 16)
                  // 填充
                  .expanded(),
            ],
          );
        }).fractionallySizedBox(heightFactor: 0.9);
      },
    );
  }
}
