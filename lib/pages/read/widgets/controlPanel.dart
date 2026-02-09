
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/pages/read/widgets/showCatalogue.dart';
import 'package:styled_widget/styled_widget.dart';

import '../read_controller.dart';
import 'navButton.dart';

class ControlPanel extends StatefulWidget {
  const ControlPanel({super.key});


  @override
  State createState() => _ControlPanelState();
}

class _ControlPanelState extends State<ControlPanel> {
  final controller = Get.find<ReadController>();

  @override
  Widget build(BuildContext context) {
    return Container();
  }

  /// 构建控制面板
  Widget buildControlPanel(BuildContext context) {
    return Obx(() {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: controller.showControl.value
            ? buildControlContent(controller)
            : const SizedBox.shrink(),
      );
    });
  }

  /// 控制面板内容
  Widget buildControlContent(ReadController controller) {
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
    return [
      const Gap(8),
      // 设置选项
      _buildSettingsSection(theme),
      const Gap(8),
      // 导航按钮
      _buildNavigationButtons(theme),
      Gap(MediaQuery.of(context).padding.bottom + 8),
    ]
        .toColumn(mainAxisSize: MainAxisSize.min)
        .parent(({required child}) => SafeArea(top: false, child: child))
        .decorated(
      color: theme.panelColor,
      border: Border(
        top: BorderSide(color: theme.text.withValues(alpha: 0.1), width: 1),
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
          // 字体大小
          _buildFontSizeControl(theme),
          const SizedBox(height: 12),
          // 翻页模式
          _buildPageModeSelector(theme),
        ],
      ),
    );
  }



  /// 构建主题选择器
  Widget _buildThemeSelector(ReadTheme currentTheme) {
    return [
      Text('主题:', style: TextStyle(fontSize: 16, color: currentTheme.text)),
      const Gap(12),
      ...ReadTheme.values.map((theme) {
        final isSelected = controller.readTheme.value == theme;
        return Text(
          theme.name,
          style: TextStyle(
            color: theme.text,
            fontSize: 14,
            fontWeight: isSelected
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ).center().decorated(
          color: theme.background,
          border: Border.all(
            color: isSelected
                ? Colors.blue
                : theme.text.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(6),
        ).constrained(width: 70, height: 32).gestures(onTap: () => controller.setTheme(theme, context)).padding(right: 12);
      }),
    ].toRow(mainAxisAlignment: MainAxisAlignment.start);
  }

  /// 构建字体大小控制
  Widget _buildFontSizeControl(ReadTheme theme) {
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
    return [
      // 上一章
      buildNavButton(
        icon: Icons.chevron_left,
        label: '上一章',
        onPressed: controller.previousPage,
        theme: theme,
      ).expanded(),
      const Gap(16),
      // 目录
      buildNavButton(
        icon: Icons.list,
        label: '目录',
        onPressed: () => showCatalogue(context, theme),
        theme: theme,
      ).expanded(),
      const Gap(16),
      // 下一章
      buildNavButton(
        icon: Icons.chevron_right,
        label: '下一章',
        onPressed: controller.nextPage,
        theme: theme,
        isRight: true,
      ).expanded(),
    ].toRow().padding(horizontal: 16, bottom: 16);
  }


}
