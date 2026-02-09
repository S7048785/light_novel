import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:styled_widget/styled_widget.dart';

import '../read_controller.dart';

void showCatalogue(BuildContext context, ReadTheme theme) {
  final controller = Get.find<ReadController>();
  controller.getCatalogue();

  showModalBottomSheet(
    context: context,
    backgroundColor: theme.background,
    isScrollControlled: true,
    builder: (context) {
      return Obx(() {
        if (controller.isCatalogueLoading.value) {
          return CircularProgressIndicator().center();
        }

        // 延迟滚动到当前章节
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.itemScrollController.scrollTo(
            index: controller.catalogueIndex.value,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOutCubic,
          );
        });

        return [
          // 标题栏
          [
            Text("目录", style: TextStyle(fontSize: 18, color: theme.text)),
            IconButton(
              icon: Icon(Icons.close),
              color: theme.text,
              onPressed: () => Navigator.pop(context),
            ),
          ]
              .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
              .padding(horizontal: 16, vertical: 6),
          // 章节列表
          ScrollablePositionedList.builder(
            itemScrollController: controller.itemScrollController,
            itemCount: controller.catalogue.length,
            itemBuilder: (context, index) {
              final catalogue = controller.catalogue[index];
              if (catalogue.chapterId == null) {
                return Text(
                  catalogue.name,
                  style: TextStyle(
                    fontSize: 16,
                    color: theme.text,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                )
                    .constrained(width: double.infinity)
                    .padding(top: 12, bottom: 8);
              }
              // 该卷下的所有章节
              return ListTile(
                dense: true,
                title: Text(
                  catalogue.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, color: theme.text),
                ),
                onTap: () {
                  Navigator.pop(context);
                  controller.goToChapter(catalogue.chapterId!);
                },
              ).backgroundColor(
                controller.chapterId == catalogue.chapterId
                    ? theme.panelColor
                    : theme.background,
              );
            },
          )
              .parent(({required Widget child}) => Scrollbar(child: child))
              .paddingOnly(bottom: 16)
              .expanded(),
        ].toColumn();
      }).fractionallySizedBox(heightFactor: 0.8);
    },
  );
}
