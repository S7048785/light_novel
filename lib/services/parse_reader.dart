import 'dart:io';
import 'dart:typed_data';

import 'package:gbk_codec/gbk_codec.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:xpath_selector_html_parser/xpath_selector_html_parser.dart';

import '../models/book.dart';
import '../utils/request.dart';

class ParseReader {
  // 发送请求
  static Future<BookContent> request(String bookId, String chapter) async {
    var response = await dioRequest.get("/novel/${bookId.length <= 3 ? 0 : bookId.substring(0, 1)}/$bookId/$chapter");
    String htmlString = gbk_bytes.decode(response.data);
    // Uint8List html = File('read.html').readAsBytesSync();
    // String htmlString = gbk_bytes.decode(html);
    return parseHtml(htmlString, bookId);
  }

  static Future<BookContent> parseHtml(String htmlString, String bookId) async {

    dom.Document doc = parse(htmlString);

    final title = doc.querySelector("#title")!.text;
    // final content = doc.querySelector("#content")!.text
    //     .replaceFirst("\n本文来自 轻小说文库(http://www.wenku8.com)", "");
    final contentSelector = doc.querySelector("#content")!;
    var contentList = <String>[];
    for( var i = 2; i < contentSelector.nodes.length; i += 4 ) {
      contentList.add(contentSelector.nodes[i].text!.replaceFirst("\n", "").replaceAll(" ", ""));
    }

    final prevChapter = doc.documentElement!.queryXPath('//*[@id="foottext"]/a[3]').node!.attributes["href"]!;
    final nextChapter = doc.documentElement!.queryXPath('//*[@id="foottext"]/a[4]').node!.attributes["href"]!;

    return BookContent(title: title, contents: contentList, prevChapter: prevChapter, nextChapter: nextChapter);
  }

}