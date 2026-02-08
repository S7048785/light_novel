import 'package:gbk_codec/gbk_codec.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:light_novel/models/book.dart';
import 'package:light_novel/utils/request.dart';
import 'package:xpath_selector_html_parser/xpath_selector_html_parser.dart';

class ParseDetail {
  // 发送请求
  static Future<BookDetail> request(String bookId) async {
    var response = await dioRequest.get("/book/$bookId.htm");
    String htmlString = gbk_bytes.decode(response.data);

    return parseHtml(htmlString, bookId);
  }

  static Future<BookDetail> parseHtml(String htmlString, String bookId) async {

    dom.Document doc = parse(htmlString);

    final [tab1, tab2] = doc.querySelectorAll("#content > div:nth-child(1) > table");
    // 书名
    final nameSelector = tab1.querySelector("tbody > tr > td > table > tbody > tr > td > span > b");
    // 基本信息
    final infosSelector = tab1.querySelectorAll("tbody > tr:nth-child(2) > td");

    // 标签
    final tagsSelector = doc.documentElement!.queryXPath('//*[@id="content"]/div[1]/table[2]/tbody/tr/td[2]/span[1]/b');
    // 简介
    final introsSelector = doc.documentElement!.queryXPath('//*[@id="content"]/div[1]/table[2]/tbody/tr/td[2]/span[6]');
    final lastChapterSelector = doc.documentElement!.queryXPath('//*[@id="content"]/div[1]/table[2]/tbody/tr/td[2]/span[4]/a');

    final name = nameSelector!.text;
    final infos = infosSelector;
    final tag = tagsSelector.node!.text!;
    final intros = introsSelector.node!.text!;
    final lastChapter = lastChapterSelector.node!.text!;

    return BookDetail(
      name: name,
      author: infos[1].text,
      status: infos[2].text,
      lastUpdatedTime: infos[3].text,
      wordCount: infos[4].text,
      intro: intros,
      tags: tag,
      lastChapter: lastChapter,
      picUrl: "http://img.wenku8.com/image/${bookId.length <= 3 ? '0' : bookId.substring(0, 1)}/$bookId/${bookId}s.jpg",
    );

    // print("name: $name, infos: ${infos.map((e) => e.text).toString()}, tags: $tag, intros: $intros, lastChapter: $lastChapter");
  }
}