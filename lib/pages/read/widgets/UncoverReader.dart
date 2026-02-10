import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/utils/ToastUtil.dart';

import '../read_controller.dart';

class UncoverReader extends StatefulWidget {
  const UncoverReader({super.key});

  @override
  _UncoverReaderState createState() => _UncoverReaderState();
}

class _UncoverReaderState extends State<UncoverReader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // 当前拖动偏移量
  double dragOffset = 0.0;

  final controller = Get.find<ReadController>();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    if (controller.pages.isEmpty) {
      return Container(
        color: controller.readTheme.value.background,
        child: Center(
          widthFactor: 0.5,
          heightFactor: 0.5,
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          dragOffset += details.primaryDelta!;
        });
      },
      onTapUp: (details) => _handleTap(details, width),
      onHorizontalDragEnd: (details) {
        // 判断滑动距离，决定是翻页还是回弹
        if (dragOffset.abs() > width / 4) {
          if (dragOffset < 0 &&
              controller.currentPage.value < controller.pages.length - 1) {
            // 向左滑，去下一页
            _animateTo(-width).then((_) {
              setState(() {
                controller.currentPage.value++;
                dragOffset = 0;
              });
            });
          } else if (dragOffset > 0 && controller.currentPage.value > 0) {
            // 向右滑，回上一页
            _animateTo(width).then((_) {
              setState(() {
                controller.currentPage.value--;
                dragOffset = 0;
              });
            });
          } else if (controller.currentPage.value ==
              controller.pages.length - 1) {
            // 加载下一章
            if (!controller.loadNextChapter()) {
              // 若无下一章则回弹
              _animateTo(0);
              ToastUtil.showText('已到末尾');
            }
          } else if (controller.currentPage.value == 0) {
            // 加载上一章
            if (!controller.loadPrevChapter()) {
              // 若无上一章则回弹
              _animateTo(0);
              ToastUtil.showText('已经是第一章了');
            }
          } else {
            _animateTo(0);
          }
        }
      },
      child: Stack(
        children: [
          // 【底层】下一页或上一页（不动）
          if (dragOffset < 0 &&
              controller.currentPage.value < controller.pages.length - 1)
            _buildPageContent(
              controller.pages[controller.currentPage.value + 1],
              controller.currentPage.value + 1,
            ), // 预读下一页
          if (dragOffset > 0 && controller.currentPage.value > 0)
            _buildPageContent(
              controller.pages[controller.currentPage.value - 1],
              controller.currentPage.value - 1,
            ), // 预读上一页
          // 【顶层】当前页（跟随手指滑动）
          Transform.translate(
            offset: Offset(dragOffset, 0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Obx(
                () => _buildPageContent(
                  controller.pages[controller.currentPage.value],
                  controller.currentPage.value,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 处理点击事件（根据翻页模式判定区域）
  void _handleTap(TapUpDetails details, double width) {
    // 如果控制面板已显示，点击任意位置关闭
    if (controller.showControl.value) {
      controller.hideControls();
      return;
    }

    final localPosition = details.localPosition;

    // 平移模式：点击左侧1/3上一页，点击右侧1/3下一页，点击中间显示菜单
    if (localPosition.dx < width / 3) {
      // 向右滑，回上一页
      if (controller.currentPage.value == 0) {
        // 加载上一章
        controller.loadPrevChapter();
      } else {
        _animateTo(width).then((_) {
          setState(() {
            controller.currentPage.value--;
            dragOffset = 0;
          });
        });
      }
    } else if (localPosition.dx > width * 2 / 3) {
      if (controller.currentPage.value == controller.pages.length - 1) {
        // 加载下一章
        controller.loadNextChapter();
      } else {
        // 向左滑，去下一页
        _animateTo(-width).then((_) {
          setState(() {
            controller.currentPage.value++;
            dragOffset = 0;
          });
        });
      }
    } else {
      // 点击中间：显示控制面板
      controller.toggleControl();
    }
  }

  /// 滑动到当前阅读页指定位置
  Future<void> _animateTo(double target) async {
    final start = dragOffset;
    _controller.reset();
    final animation = Tween<double>(
      begin: start,
      end: target,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.addListener(() {
      setState(() {
        dragOffset = animation.value;
      });
    });
    await _controller.forward();
  }

  Widget _buildPageContent(String content, int index) {
    final theme = controller.readTheme.value;
    final isFirstPage = index == 0;

    return Container(
      color: theme.background,
      child: Padding(
        padding: const EdgeInsets.only(
          left: 16,
          right: 16,
          top: 40,
          bottom: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isFirstPage)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.bookContent.value.title,
                    style: TextStyle(
                      fontSize: controller.fontSize.value + 4,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                content,
                style: TextStyle(
                  fontSize: controller.fontSize.value.toDouble(),
                  color: theme.text,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${index + 1} / ${controller.pages.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.text.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
