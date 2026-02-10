import 'package:gbk_codec/gbk_codec.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:light_novel/models/book.dart';
import 'package:light_novel/utils/request.dart';

class ParseHtmlService {
  
  static Future<dynamic> request() async {
    final res = await dioRequest.get("/index.php");

    String htmlString = gbk_bytes.decode(res.data);
    dom.Document doc = parse(htmlString);
    final caption = doc.querySelector("caption")?.text;
    if (caption != null) {
      final data = await Future.wait([parseHtmlSides(doc), parseHtmlCenter(doc), parseHtmlUpdates(doc)]);

      return {
        'sides': data[0],
        'center': data[1],
        'updates': data[2],
      };
      print(caption);
    } else {
      // 需登录
      throw Exception('Need login');
    }

  }

  /// 侧边小说数据: 今日热榜、本月热点、最受关注
  static Future<Map<String, List<BookItemSimple>>> parseHtmlSides(dom.Document doc) async {
    // 提取bookId
    final pattern = RegExp(r'\d+');

    var bookList = {
      'today': <BookItemSimple>[],
      'month': <BookItemSimple>[],
      'recent': <BookItemSimple>[],
    };
    // 直接同步解析，安全高效
    final blocks = doc.querySelectorAll('#right > .block');

    for (var block in blocks) {
      final titleSpan = block.querySelector('.blocktitle .txt');
      final titleText = titleSpan?.text ?? '';
      final list = <BookItemSimple>[];

      // 提取该 block 下的所有 a 标签
      final links = block.querySelectorAll('.blockcontent ul.ultop > li > a');
      for (var link in links) {
        final href = link.attributes['href'];
        final title = link.attributes['title'];
        if (href != null && title != null) {
          final match = pattern.stringMatch(href);
          if (match != null) {
            list.add(BookItemSimple(
              id: match,
              name: title,
              picUrl: "http://img.wenku8.com/image/${match.substring(0, 1)}/$match/${match}s.jpg",
            ));
          }
        }
      }

      // 根据标题分发到对应 key
      if (titleText == '今日热榜') {
        bookList['today'] = list;
      } else if (titleText == '本月热点') {
        bookList['month'] = list;  // ← 现在不会错！
      } else if (titleText == '最受关注') {
        bookList['recent'] = list;
      }
    }
    return bookList;
  }

  /// 中部小说数据: 新番原作、新书风云榜、本周会员推荐榜
  static Future<Map<String, List<BookItemSimple>>> parseHtmlCenter(dom.Document doc) async {
    final pattern = RegExp(r'\d+');

    var bookList = {
      'NewSeries': <BookItemSimple>[],
      'NewBook': <BookItemSimple>[],
      'weekRecommend': <BookItemSimple>[],
    };

    final blocks = doc.querySelectorAll('#centers > div > div.blockcontent');

    for (var index = 1; index < 4; index++) {
      final list = <BookItemSimple>[];

      // 提取该 block 下的所有 a 标签
      final links = blocks[index].querySelectorAll('div > div > a:nth-child(1)');
      for (var link in links) {
        final imgUrl = link.querySelector('img')!.attributes['src'];

        final href = link.attributes['href'];
        final title = link.attributes['title'];
        if (href != null && title != null) {
          final match = pattern.stringMatch(href);
          if (match != null) {
            list.add(BookItemSimple(
              id: match,
              name: title,
              picUrl: imgUrl!,
            ));
          }
        }
      }

      // 根据标题分发到对应 key
      if (index == 1) {
        bookList['NewSeries'] = list;
      } else if (index == 2) {
        bookList['NewBook'] = list;
      } else if (index == 3) {
        bookList['weekRecommend'] = list;
      }

    }
    return bookList;
  }

  /// 最近更新
  static Future<List<BookItemSimple>> parseHtmlUpdates(dom.Document doc) async {
    final li = doc.querySelectorAll(
        "#centers > div.block > div.blockcontent > ul.ulmul > li.fl.lm");

    var bookList = <BookItemSimple>[];

    for (var i = 0; i < 5; i++) {
      final bookName = li[i].querySelector('a:nth-child(1)')!.text;
      final e = li[i].querySelector('a:nth-child(3)');
      final lastChapterName = e!.text;

      // 拆分路径，过滤空字符串（因为开头有 '/'）
      List<String> parts = e.attributes['href']!.split('/').where((part) =>
      part.isNotEmpty).toList();

      final imgUrl = 'http://img.wenku8.com/image/${parts[1]}/${parts[2]}/${parts[2]}s.jpg';

      bookList.add(BookItemSimple(
        id: parts[2],
        name: bookName,
        picUrl: imgUrl,
        lastChapterName: lastChapterName,
      ));
    }
    return bookList;
  }
}