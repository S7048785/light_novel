import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/theme/theme.dart';
import 'package:styled_widget/styled_widget.dart';
import 'read_controller.dart';

class ReadPage extends StatefulWidget {
  const ReadPage({super.key});

  @override
  State<ReadPage> createState() => _ReadPageState();
}

class _ReadPageState extends State<ReadPage> {
  final controller = Get.put(ReadController());
  bool _isFirstBuild = true;

  @override
  void initState() {
    super.initState();
    controller.fetchChapterContent();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: controller.readTheme.value.background,
      body: Obx(() {
        if (controller.isLoading.value) {
          return Container(
            color: controller.readTheme.value.background,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final theme = controller.readTheme.value;

        return LayoutBuilder(
          builder: (context, constraints) {
            if (_isFirstBuild) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                controller.setScreenSize(MediaQuery.of(context).size);
                setState(() {
                  _isFirstBuild = false;
                });
              });
            }

            return GestureDetector(
              onTap: controller.toggleControl,
              onHorizontalDragEnd: (details) {
                if (controller.pageMode.value == PageMode.scroll) return;
                if (details.primaryVelocity! > 0) {
                  controller.previousPage();
                } else if (details.primaryVelocity! < 0) {
                  controller.nextPage();
                }
              },
              child: Container(
                color: theme.background,
                child: Stack(
                  children: [_buildPageView(), _buildControlPanel()],
                ),
              ),
            ).fractionallySizedBox(heightFactor: 1.0);
          },
        );
      }),
    );
  }

  /// 构建翻页视图
  Widget _buildPageView() {
    return Obx(() {
      switch (controller.pageMode.value) {
        case PageMode.slide:
          return _buildSlidePageView();
        case PageMode.scroll:
          return _buildScrollView();
      }
    });
  }

  /// 构建滑动翻页 (PageView)
  Widget _buildSlidePageView() {
    return PageView.builder(
      controller: PageController(initialPage: controller.currentPage.value),
      onPageChanged: (page) {
        controller.jumpToPage(page);
      },
      itemCount: controller.pages.length,
      itemBuilder: (context, index) {
        return _buildPageContent(controller.pages[index], index);
      },
    );
  }

  /// 构建滚动翻页 (ListView)
  Widget _buildScrollView() {
    final theme = controller.readTheme.value;
    final allContent = controller.pages.join('\n\n');

    return SingleChildScrollView(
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
            Text(
              controller.bookContent.value.title,
              style: TextStyle(
                fontSize: controller.fontSize.value + 4,
                fontWeight: FontWeight.bold,
                color: theme.text,
                height: controller.lineHeight.value,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              allContent,
              style: TextStyle(
                fontSize: controller.fontSize.value.toDouble(),
                height: controller.lineHeight.value,
                color: theme.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建单页内容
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
                      height: controller.lineHeight.value,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            Expanded(
              child: Text(
                content,
                style: TextStyle(
                  fontSize: controller.fontSize.value.toDouble(),
                  height: controller.lineHeight.value,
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

  /// 构建控制面板
  Widget _buildControlPanel() {
    return Obx(() {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: controller.showControl.value
            ? _buildControlContent()
            : const SizedBox.shrink(),
      );
    });
  }

  /// 控制面板内容
  Widget _buildControlContent() {
    final theme = controller.readTheme.value;

    return Stack(
      children: [
        // 点击关闭
        Positioned.fill(
          child: GestureDetector(
            onTap: controller.hideControls,
            child: Container(color: Colors.transparent),
          ),
        ),
        // 顶部栏
        Positioned(top: 0, left: 0, right: 0, child: _buildTopBar(theme)),
        // 底部栏
        Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomBar(theme)),
      ],
    );
  }

  /// 顶部栏
  Widget _buildTopBar(ReadTheme theme) {
    return Container(
      color: theme.panelColor,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: theme.text),
                onPressed: () => Get.back(),
              ),
              Expanded(
                child: Text(
                  controller.bookContent.value.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 底部栏
  Widget _buildBottomBar(ReadTheme theme) {
    return Container(
      color: theme.panelColor,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            // 设置选项
            _buildSettingsSection(theme),
            const SizedBox(height: 8),
            // 导航按钮
            _buildNavigationButtons(theme),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }

  /// 构建设置区域
  Widget _buildSettingsSection(ReadTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 主题选择
          _buildThemeSelector(theme),
          const SizedBox(height: 12),
          // 字体大小和行距
          _buildFontAndLineSizeControl(theme),
          const SizedBox(height: 12),
          // 翻页模式
          _buildPageModeSelector(theme),
        ],
      ),
    );
  }

  /// 构建主题选择器
  Widget _buildThemeSelector(ReadTheme currentTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text('主题:', style: TextStyle(fontSize: 16, color: currentTheme.text)),
        const SizedBox(width: 12),
        ...ReadTheme.values.map((theme) {
          final isSelected = controller.readTheme.value == theme;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => controller.setTheme(theme, context),
              child: Container(
                width: 70,
                height: 32,
                decoration: BoxDecoration(
                  color: theme.background,
                  border: Border.all(
                    color: isSelected
                        ? Colors.blue
                        : theme.text.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    theme.name,
                    style: TextStyle(
                      color: theme.text,
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  /// 构建字体大小和行距控制
  Widget _buildFontAndLineSizeControl(ReadTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // 字体大小
        Text('字体:', style: TextStyle(fontSize: 16, color: theme.text)),
        const SizedBox(width: 8),
        IconButton(
          icon: Icon(Icons.remove, color: theme.text, size: 20),
          onPressed: controller.decreaseFontSize,
          constraints: BoxConstraints.tightFor(width: 36, height: 36),
        ),
        Obx(
          () => SizedBox(
            width: 36,
            child: Text(
              '${controller.fontSize.value}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.text,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.add, color: theme.text, size: 20),
          onPressed: controller.increaseFontSize,
          constraints: BoxConstraints.tightFor(width: 36, height: 36),
        ),
        const SizedBox(width: 24),
        // 行距
        Text('行距:', style: TextStyle(fontSize: 16, color: theme.text)),
        const SizedBox(width: 8),
        IconButton(
          icon: Icon(Icons.remove, color: theme.text, size: 20),
          onPressed: controller.decreaseLineHeight,
          constraints: BoxConstraints.tightFor(width: 36, height: 36),
        ),
        Obx(
          () => SizedBox(
            width: 36,
            child: Text(
              controller.lineHeight.value.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.text,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.add, color: theme.text, size: 20),
          onPressed: controller.increaseLineHeight,
          constraints: BoxConstraints.tightFor(width: 36, height: 36),
        ),
      ],
    );
  }

  /// 构建翻页模式选择
  Widget _buildPageModeSelector(ReadTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text('翻页:', style: TextStyle(fontSize: 16, color: theme.text)),
        const SizedBox(width: 12),
        ...PageMode.values.map((mode) {
          final isSelected = controller.pageMode.value == mode;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                controller.togglePageMode();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.blue.withValues(alpha: 0.3)
                      : theme.text.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: isSelected
                        ? Colors.blue
                        : theme.text.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  mode.name,
                  style: TextStyle(
                    color: isSelected ? Colors.blue : theme.text,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  /// 构建导航按钮
  Widget _buildNavigationButtons(ReadTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // 上一章
          Expanded(
            child: _buildNavButton(
              icon: Icons.chevron_left,
              label: '上一章',
              onPressed: controller.previousPage,
              theme: theme,
            ),
          ),
          const SizedBox(width: 16),
          // 目录
          Expanded(
            child: _buildNavButton(
              icon: Icons.list,
              label: '目录',
              onPressed: () => showCatalogue(theme),
              theme: theme,
            ),
          ),
          const SizedBox(width: 16),
          // 下一章
          Expanded(
            child: _buildNavButton(
              icon: Icons.chevron_right,
              label: '下一章',
              onPressed: controller.nextPage,
              theme: theme,
              isRight: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required ReadTheme theme,
    bool isRight = false,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: theme.text.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: theme.text.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isRight) const SizedBox(width: 4),
            Icon(icon, color: theme.text, size: 20),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: theme.text, fontSize: 14)),
            if (!isRight) const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  void showCatalogue(ReadTheme theme) {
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
            ListView.builder(
                  itemCount: controller.catalogue.length,
                  itemBuilder: (context, index) {
                    final catalogue = controller.catalogue[index];
                    return [
                      // 卷名
                      Text(
                            catalogue.name,
                            style: TextStyle(
                              fontSize: 16,
                              color: theme.text,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          )
                          .constrained(width: double.infinity)
                          .padding(top: 12, bottom: 8)
                          ,
                      // 该卷下的所有章节
                      ...catalogue.list.map(
                        (chapter) =>
                            ListTile(
                              // 紧凑模式
                              dense: true,
                              title: Text(
                                chapter.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: theme.text,
                                ),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                controller.goToChapter(chapter.chapterId);
                              },
                            ).backgroundColor(
                              controller.chapterId == chapter.chapterId
                                  ? theme.panelColor
                                  : theme.background,
                            ),
                      ),
                    ].toColumn(crossAxisAlignment: CrossAxisAlignment.center);
                  },
                )
                // 滚动条
                .parent(({required Widget child}) => Scrollbar(child: child))
                .paddingOnly(bottom: 16)
                // 填充
                .expanded(),
          ].toColumn();
        }).fractionallySizedBox(heightFactor: 0.8);
      },
    );
  }
}
