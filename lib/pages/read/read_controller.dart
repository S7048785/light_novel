import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../../models/book.dart';
import '../../models/history_item.dart';
import '../../services/hive_service.dart';
import '../../services/parse_catalogue.dart';
import '../../services/parse_reader.dart';
import '../../stores/read_settings_store.dart';

/// 阅读主题类型
enum ReadTheme {
  cream('羊皮纸', Color(0xFFF5F0E6), Color(0xFF5D4E37), Color(0xffe7e2d6)),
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
  late String bookName;

  // 翻页控制器（用于滑动模式）
  final pageController = PageController();

  // 滚动控制器（用于滚动模式）
  final scrollController = ScrollController();

  // 当前章节内容
  final bookContent = BookContent(
    title: '',
    contents: [],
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
  final fontSize = 20.obs; // 字体大小
  final readTheme = Get.isDarkMode ? ReadTheme.dark.obs : ReadTheme.cream.obs; // 阅读主题（根据系统主题初始化）
  final pageMode = PageMode.slide.obs; // 翻页模式

  // 是否显示控制栏
  final showControl = false.obs;

  // 屏幕尺寸（用于分页计算）
  Size screenSize = Size.zero;

  // 目录数据
  final catalogue = <Catalogue2>[].obs;
  // 目录索引
  final catalogueIndex = 0.obs;
  // 目录加载状态
  final isCatalogueLoading = false.obs;
  final hiveService = Get.find<HiveService>();

  @override
  void onInit() {
    super.onInit();
    bookId = Get.arguments['bookId'] ?? '';
    chapterId = Get.arguments['chapterId'] ?? '';

    // 异步加载持久化的阅读设置
    _loadSettings();

    // 根据系统主题设置阅读主题
    readTheme.value = Get.isDarkMode ? ReadTheme.dark : ReadTheme.cream;
  }

  @override
  void onClose() {
    pageController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  /// 加载设置
  Future<void> _loadSettings() async {
    final settings = await ReadSettingsStore.loadAllSettings();
    fontSize.value = settings.fontSize;
    pageMode.value = settings.pageMode;
  }

  /// 获取章节内容
  Future<void> fetchChapterContent() async {
    isLoading.value = true;
    currentPage.value = 0; // 重置页码
    try {
      final content = await ParseReader.request(bookId, chapterId);
      bookContent.value = content;
      // 找到当前章节的索引
      for (var index = 0; index < catalogue.length; index++) {
        if (catalogue[index].chapterId == chapterId) {
          catalogueIndex.value = index;
          // 立即计算分页
          if (screenSize.width > 0 && screenSize.height > 0) {
            calculatePages();
          }
          return;
        }
      }
      // 如果屏幕尺寸已设置，立即计算分页
      if (screenSize.width > 0 && screenSize.height > 0) {
        calculatePages();
      }
    } catch (e) {
      print('获取章节内容失败: $e');
    } finally {
      isLoading.value = false;
    }
  }



  /// 设置屏幕尺寸并计算分页
  void setScreenSize(Size size) {
    screenSize = size;
    if (bookContent.value.contents.isNotEmpty) {
      // 有内容就计算分页
      calculatePages();
    }
  }

  /// 使用 TextPainter 计算分页
  void calculatePages() {
    if (bookContent.value.contents.isEmpty) return;
    if (screenSize.width == 0 || screenSize.height == 0) return;

    pages.clear();

    // 基础边距
    final horizontalPadding = 32.0; // 16 * 2
    final baseVerticalPadding = 80.0; // 40 * 2 顶部底部 padding
    final pageNumberHeight = 30.0; // 页码区域高度

    // 根据字体大小动态调整边距
    final fontSizeDp = fontSize.value.toDouble();

    // 标题高度估计（第一页需要）
    final titleHeight = fontSizeDp; // 标题字体

    final contentWidth = screenSize.width - horizontalPadding;
    // 可用内容高度 = 屏幕高度 - 基础边距 - 页码区域
    final availableHeight = screenSize.height - baseVerticalPadding - pageNumberHeight - 180; // 150不能动, 因为_buildPageContent里的padding的top和bottom已提前设置

    // 创建 TextPainter
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    painter.text = const TextSpan(text: '测试');
    painter.layout(maxWidth: contentWidth);

    // 第一页的可用高度（减去标题）
    final firstPageHeight = availableHeight - titleHeight;
    // 后续页面的可用高度
    final normalPageHeight = availableHeight;

    if (contentWidth <= 0 || firstPageHeight <= 0) return;

    final textStyle = TextStyle(
      fontSize: fontSizeDp,
      color: readTheme.value.text,
    );

    // 直接使用 contents（已按行分割的数组），过滤空行
    final paragraphs = bookContent.value.contents.where((p) => p.trim().isNotEmpty).toList();

    String currentPageText = '';
    bool isFirstPage = true;
    double currentPageHeightLimit = firstPageHeight;

    for (final paragraph in paragraphs) {
      if (paragraph.trim().isEmpty) continue;

      // 测试添加这个段落是否会超出页面
      final testText = currentPageText.isEmpty ? paragraph : '$currentPageText\n\n$paragraph';
      painter.text = TextSpan(text: testText, style: textStyle);
      painter.layout(maxWidth: contentWidth);

      if (painter.height < currentPageHeightLimit) {
        // 当前段落可以添加到这个页面
        currentPageText = testText;
      } else if (painter.height == currentPageHeightLimit) {
        // 恰好填满页面，添加并保存
        currentPageText = testText;
        pages.add(currentPageText);
        currentPageText = '';
        isFirstPage = false;
        currentPageHeightLimit = normalPageHeight;
      } else {
        // 当前段落会使页面溢出
        if (currentPageText.isNotEmpty) {
          // 保存当前页面
          pages.add(currentPageText);
          currentPageText = '';
          isFirstPage = false;
          currentPageHeightLimit = normalPageHeight;
        }
        // 开始新页面
        // 检查单个段落是否会超出整个页面
        painter.text = TextSpan(text: paragraph, style: textStyle);
        painter.layout(maxWidth: contentWidth);

        if (painter.height > currentPageHeightLimit) {
          // 单个段落太长，需要按字符分割
          currentPageText = _splitParagraph(paragraph, painter, textStyle, contentWidth, currentPageHeightLimit, pages);
          isFirstPage = false;
          currentPageHeightLimit = normalPageHeight;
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

  /// 分割过长的段落，返回剩余未填满页面的文本
  String _splitParagraph(String paragraph, TextPainter painter, TextStyle textStyle, double maxWidth, double maxHeight, List<String> pages) {
    String currentText = '';
    final chars = paragraph.runes.map((r) => String.fromCharCode(r)).toList();

    for (int i = 0; i < chars.length; i++) {
      final testText = currentText + chars[i];
      painter.text = TextSpan(text: testText, style: textStyle);
      painter.layout(maxWidth: maxWidth);

      if (painter.height < maxHeight) {
        currentText = testText;
      } else if (painter.height == maxHeight) {
        // 恰好填满页面
        pages.add(testText);
        return '';
      } else {
        // 当前字符导致溢出
        if (currentText.isNotEmpty) {
          pages.add(currentText);
        }
        // 如果单个字符就超出一页（极端情况），直接添加
        if (i == chars.length - 1) {
          pages.add(chars[i]);
          return '';
        } else {
          currentText = chars[i];
        }
      }
    }
    // 返回剩余未填满页面的文本
    return currentText;
  }

  /// 切换到下一页
  void nextPage() {
    if (currentPage.value < totalPages.value - 1) {
      currentPage.value++;
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    }
  }

  /// 切换到上一页
  void previousPage() {
    if (currentPage.value > 0) {
      currentPage.value--;
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    } else if (bookContent.value.prevChapter.isNotEmpty) {
      _loadPrevChapter();
    }
  }

  /// 跳转到指定页
  void jumpToPage(int page) {
    if (page >= 0 && page < totalPages.value) {
      currentPage.value = page;
      scrollController.jumpTo(page.toDouble());
    }
  }

  /// 滚动到指定位置（滚动模式用）
  void scrollTo(double offset) {
    scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.linear,
    );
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
    AdaptiveTheme.of(context).toggleThemeMode(useSystem: false);

    // 同步保存阅读设置
    ReadSettingsStore.saveFontSize(fontSize.value);
    ReadSettingsStore.savePageMode(pageMode.value);

    calculatePages();
  }

  /// 增大字体
  void increaseFontSize() {
    if (fontSize.value < 26) {
      fontSize.value += 2;
      ReadSettingsStore.saveFontSize(fontSize.value);
      calculatePages();
    }
  }

  /// 减小字体
  void decreaseFontSize() {
    if (fontSize.value > 13) {
      fontSize.value -= 2;
      ReadSettingsStore.saveFontSize(fontSize.value);
      calculatePages();
    }
  }

  /// 切换翻页模式
  void togglePageMode() {
    final modes = PageMode.values;
    final currentIndex = modes.indexOf(pageMode.value);
    pageMode.value = modes[(currentIndex + 1) % modes.length];
    ReadSettingsStore.savePageMode(pageMode.value);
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
  final ItemScrollController itemScrollController = ItemScrollController();

  /// 获取目录
  Future<void> getCatalogue() async {
    if (catalogue.isNotEmpty) {
      return;
    };

    isCatalogueLoading.value = true;
    try {
      catalogue.value = await ParseCatalogue.request(bookId);
// 找到当前章节的索引
      for (var index = 0; index < catalogue.length; index++) {
        if (catalogue[index].chapterId == chapterId) {
          catalogueIndex.value = index;
          return;
        }
      }
    } catch (e) {
      print('获取目录失败: $e');
    } finally {
      isCatalogueLoading.value = false;
    }
  }

  /// 跳转到章节
  void goToChapter(String chapterId) {
    this.chapterId = chapterId;
    fetchChapterContent();
    showControl.value = false;
  }

  /// 加载下一页
  /// [return] 是否成功加载下一页
  bool loadNextChapter() {
    // 是否有下一页
    if (!bookContent.value.nextChapter.contains('lastchapter')) {
      goToChapter(bookContent.value.nextChapter);
      return true;
    }
    return false;
  }

  /// 加载上一页
  /// [return] 是否成功加载上一页
  bool loadPrevChapter() {
    // 是否有上一页
    if (!bookContent.value.prevChapter.endsWith('index.htm')) {
      goToChapter(bookContent.value.prevChapter);
      return true;
    }
    return false;
  }
}
