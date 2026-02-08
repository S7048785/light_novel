import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/book.dart';
import '../../services/parse_reader.dart';

/// 阅读主题类型
enum ReadTheme {
  cream('羊皮纸', Color(0xFFF5F0E6), Color(0xFF5D4E37), Color(0xFF3D3218)),
  dark('深色', Color(0xFF1A1A1A), Color(0xFFCCCCCC), Color(0xFF2A2A2A));

  final String name;
  final Color background;
  final Color text;
  final Color panelColor;

  const ReadTheme(this.name, this.background, this.text, this.panelColor);
}

/// 翻页模式
enum PageMode {
  slide('平移'),
  scroll('滚动');

  final String name;
  const PageMode(this.name);
}

class ReadController extends GetxController {
  // 书籍信息
  late String bookId;
  late String chapterId;

  // 当前章节内容
  final bookContent = BookContent(
    title: '',
    content: '',
    prevChapter: '',
    nextChapter: '',
  ).obs;

  // 分页后的文本列表（每一页的文本内容）
  final pages = <String>[].obs;

  // 当前页码
  final currentPage = 0.obs;

  // 总页数
  final totalPages = 0.obs;

  // 加载状态
  final isLoading = true.obs;

  // 阅读设置
  final fontSize = 18.obs; // 字体大小
  final lineHeight = 1.8.obs; // 行间距
  final readTheme = Get.isDarkMode ? ReadTheme.dark.obs : ReadTheme.cream.obs; // 阅读主题（根据系统主题初始化）
  final pageMode = PageMode.slide.obs; // 翻页模式

  // 是否显示控制栏
  final showControl = false.obs;

  // 屏幕尺寸（用于分页计算）
  Size screenSize = Size.zero;

  @override
  void onInit() {
    super.onInit();
    bookId = Get.arguments['bookId'] ?? '';
    chapterId = Get.arguments['chapterId'] ?? '';

    // 根据系统主题设置初始阅读主题
    readTheme.value = Get.isDarkMode ? ReadTheme.dark : ReadTheme.cream;
  }

  /// 获取章节内容
  Future<void> fetchChapterContent() async {
    isLoading.value = true;
    try {
      final content = await ParseReader.request(bookId, chapterId);
      bookContent.value = content;
      // 分页会在设置屏幕尺寸后执行
    } catch (e) {
      print('获取章节内容失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// 设置屏幕尺寸并计算分页
  void setScreenSize(Size size) {
    if (screenSize == size) return;
    screenSize = size;
    if (bookContent.value.content.isNotEmpty) {
      calculatePages();
    }
  }

  /// 使用 TextPainter 计算分页
  void calculatePages() {
    if (bookContent.value.content.isEmpty) return;
    if (screenSize.width == 0 || screenSize.height == 0) return;

    pages.clear();

    // 计算内容区域大小（留出上下左右边距）
    // 水平边距: 16 * 2 = 32
    // 垂直边距: 40 + 40 = 80 (顶部+底部padding)
    // 底部页码空间: ~30
    // 第一页标题空间: ~35 (字体 + 间距)
    final horizontalPadding = 32.0;
    final verticalPadding = 110.0; // 基础边距 + 页码
    final contentWidth = screenSize.width - horizontalPadding;
    final contentHeight = screenSize.height - verticalPadding;

    if (contentWidth <= 0 || contentHeight <= 0) return;

    final textStyle = TextStyle(
      fontSize: fontSize.value.toDouble(),
      height: lineHeight.value,
      color: readTheme.value.text,
    );

    // 创建 TextPainter
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // 按段落分割文本
    final paragraphs = bookContent.value.content.split(RegExp(r'\n+')).where((p) => p.trim().isNotEmpty).toList();

    String currentPageText = '';

    for (final paragraph in paragraphs) {
      if (paragraph.trim().isEmpty) continue;

      // 测试添加这个段落是否会超出页面
      final testText = currentPageText.isEmpty ? paragraph : '$currentPageText\n$paragraph';
      painter.text = TextSpan(text: testText, style: textStyle);
      painter.layout(maxWidth: contentWidth);

      if (painter.height <= contentHeight) {
        // 当前段落可以添加到这个页面
        currentPageText = testText;
      } else {
        // 当前段落会使页面溢出
        if (currentPageText.isNotEmpty) {
          // 保存当前页面
          pages.add(currentPageText);
        }
        // 开始新页面
        // 检查单个段落是否会超出整个页面
        painter.text = TextSpan(text: paragraph, style: textStyle);
        painter.layout(maxWidth: contentWidth);

        if (painter.height > contentHeight) {
          // 单个段落太长，需要按字符分割
          currentPageText = _splitParagraph(paragraph, painter, textStyle, contentWidth, contentHeight);
        } else {
          currentPageText = paragraph;
        }
      }
    }

    // 保存最后一页
    if (currentPageText.isNotEmpty) {
      pages.add(currentPageText);
    }

    totalPages.value = pages.length;
    if (currentPage.value >= pages.length) {
      currentPage.value = 0;
    }
  }

  /// 分割过长的段落
  String _splitParagraph(String paragraph, TextPainter painter, TextStyle textStyle, double maxWidth, double maxHeight) {
    String currentText = '';
    final chars = paragraph.runes.map((r) => String.fromCharCode(r)).toList();

    for (int i = 0; i < chars.length; i++) {
      final testText = currentText + chars[i];
      painter.text = TextSpan(text: testText, style: textStyle);
      painter.layout(maxWidth: maxWidth);

      if (painter.height <= maxHeight) {
        currentText = testText;
      } else {
        // 当前字符导致溢出
        if (currentText.isNotEmpty) {
          pages.add(currentText);
        }
        // 如果单个字符就超出一页（极端情况），直接添加
        if (i == chars.length - 1) {
          pages.add(chars[i]);
          currentText = '';
        } else {
          currentText = chars[i];
        }
      }
    }

    return currentText;
  }

  /// 切换到下一页
  void nextPage() {
    if (currentPage.value < totalPages.value - 1) {
      currentPage.value++;
    } else if (bookContent.value.nextChapter.isNotEmpty) {
      _loadNextChapter();
    }
  }

  /// 切换到上一页
  void previousPage() {
    if (currentPage.value > 0) {
      currentPage.value--;
    } else if (bookContent.value.prevChapter.isNotEmpty) {
      _loadPrevChapter();
    }
  }

  /// 跳转到指定页
  void jumpToPage(int page) {
    if (page >= 0 && page < totalPages.value) {
      currentPage.value = page;
    }
  }

  /// 加载下一章
  void _loadNextChapter() {
    final nextUrl = bookContent.value.nextChapter;
    if (nextUrl.isNotEmpty) {
      final match = RegExp(r'/(\d+)\.htm').firstMatch(nextUrl);
      if (match != null) {
        chapterId = match.group(1)!;
        fetchChapterContent();
      }
    }
  }

  /// 加载上一章
  void _loadPrevChapter() {
    final prevUrl = bookContent.value.prevChapter;
    if (prevUrl.isNotEmpty) {
      final match = RegExp(r'/(\d+)\.htm').firstMatch(prevUrl);
      if (match != null) {
        chapterId = match.group(1)!;
        fetchChapterContent();
      }
    }
  }

  /// 设置指定主题
  void setTheme(ReadTheme theme, BuildContext context) {
    if (theme == readTheme.value) return;
    readTheme.value = theme;
    AdaptiveTheme.of(context).toggleThemeMode();

    calculatePages();
  }

  /// 增大字体
  void increaseFontSize() {
    if (fontSize.value < 32) {
      fontSize.value += 2;
      calculatePages();
    }
  }

  /// 减小字体
  void decreaseFontSize() {
    if (fontSize.value > 12) {
      fontSize.value -= 2;
      calculatePages();
    }
  }

  /// 调整行间距
  void setLineHeight(double height) {
    lineHeight.value = height.clamp(1.4, 2.0);
    calculatePages();
  }

  /// 减小行间距
  void decreaseLineHeight() {
    if (lineHeight.value > 1.2) {
      lineHeight.value = (lineHeight.value - 0.1).clamp(1.4, 2.0);
      calculatePages();
    }
  }

  /// 增大行间距
  void increaseLineHeight() {
    if (lineHeight.value < 2.5) {
      lineHeight.value = (lineHeight.value + 0.1).clamp(1.4, 2.5);
      calculatePages();
    }
  }

  /// 切换翻页模式
  void togglePageMode() {
    final modes = PageMode.values;
    final currentIndex = modes.indexOf(pageMode.value);
    pageMode.value = modes[(currentIndex + 1) % modes.length];
  }

  /// 切换控制栏显示
  void toggleControl() {
    showControl.value = !showControl.value;
  }

  /// 显示控制栏
  void showControls() {
    showControl.value = true;
  }

  /// 隐藏控制栏
  void hideControls() {
    showControl.value = false;
  }
}
