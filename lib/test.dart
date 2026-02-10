import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gbk_codec/gbk_codec.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:light_novel/models/book.dart';
// import 'package:light_novel/utils/request.dart';
import 'package:xpath_selector_html_parser/xpath_selector_html_parser.dart';

class BookItem {
  String id;
  String name;
  String picUrl;

  BookItem({
    required this.id,
    required this.name,
    required this.picUrl,
  });

  factory BookItem.fromJson(Map<String, dynamic> json) => BookItem(
    id: json['id'],
    name: json['name'],
    picUrl: json['pic_url'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'pic_url': picUrl,
  };
}

final pattern = RegExp(r'\d+');

void parseHtml() {
  // 读取html.html文件
  String html = File('html.html').readAsStringSync();
// 提取bookId

  var bookList = {
    'today': <BookItem>[],
    'month': <BookItem>[],
    'recent': <BookItem>[],
  };
  // 直接同步解析，安全高效
  dom.Document doc = parse(html);

  final blocks = doc.querySelectorAll('#right > .block');

  for (var block in blocks) {
    final titleSpan = block.querySelector('.blocktitle .txt');
    final titleText = titleSpan?.text ?? '';
    final list = <BookItem>[];

    // 提取该 block 下的所有 a 标签
    final links = block.querySelectorAll('.blockcontent ul.ultop > li > a');
    for (var link in links) {
      final href = link.attributes['href'];
      final title = link.attributes['title'];
      if (href != null && title != null) {
        final match = pattern.stringMatch(href);
        if (match != null) {
          list.add(BookItem(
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
  print(jsonEncode(bookList));
}

void parseHtml2() {
  String html = File('html.html').readAsStringSync();

  var bookList = {
    'NewSeries': <BookItem>[],
    'NewBook': <BookItem>[],
    'weekRecommend': <BookItem>[],
  };

  dom.Document doc = parse(html);
  final blocks = doc.querySelectorAll('#centers > div > div.blockcontent');

  for (var index = 1; index < 4; index++) {
    final list = <BookItem>[];

    // 提取该 block 下的所有 a 标签
    final links = blocks[index].querySelectorAll('div > div > a:nth-child(1)');
    for (var link in links) {
      final imgUrl = link.querySelector('img')!.attributes['src'];

      final href = link.attributes['href'];
      final title = link.attributes['title'];
      if (href != null && title != null) {
        final match = pattern.stringMatch(href);
        if (match != null) {
          list.add(BookItem(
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
  print(jsonEncode(bookList));

}

void parseHtml3() {
  String html = File('html.html').readAsStringSync();

  dom.Document doc = parse(html);
  final li = doc.querySelectorAll("#centers > div.block > div.blockcontent > ul.ulmul > li.fl.lm");
  var bookList = <BookItemSimple>[];

  for (var i = 0; i < li.length; i++) {

    final bookName = li[i].querySelector('a:nth-child(1)')!.text;
    final e = li[i].querySelector('a:nth-child(3)');
    final lastChapterName = e!.text;

    // 拆分路径，过滤空字符串（因为开头有 '/'）
    List<String> parts = e.attributes['href']!.split('/').where((part) => part.isNotEmpty).toList();

    final imgUrl = 'http://img.wenku8.com/image/${parts[1]}/${parts[2]}/${parts[2]}s.jpg';

    print(
        "bookName: $bookName, lastChapterName: $lastChapterName, imgUrl: $imgUrl"
    );

    bookList.add(BookItemSimple(
      id: parts[2],
      name: bookName,
      picUrl: imgUrl,
      lastChapterName: lastChapterName,
    ));

    //   print(
    //     "title: ${bookNames[i].text}, lastChapterName: ${lastChapterNames[i].text}, href: ${lastChapterNames[i].attributes['href']}"
    // );
  }

  print(jsonEncode(bookList));
}

Future<void> parseDetail() async {
  Uint8List html = File('detail.html').readAsBytesSync();
  // var response = await dioRequest.get("/book/4116.htm");
  String decodedBytesText = gbk_bytes.decode(html);
  dom.Document doc = parse(decodedBytesText);

  // final ele =  doc.documentElement!.queryXPath('//*[@id="content"]/div[1]/table[2]/tbody/tr/td[2]/span[6]');
  // final text = ele!.node!.text;
  final [tab1, tab2] = doc.querySelectorAll("#content > div:nth-child(1) > table");
  // 书名
  final nameSelector = tab1.querySelector("tbody > tr > td > table > tbody > tr > td > span > b");
  // 基本信息
  final infosSelector = tab1.querySelectorAll("tbody > tr:nth-child(2) > td");

  // 标签
  final tagsSelector = tab2.querySelector("tbody > tr > td > span > b");
  // 简介
  final introsSelector = doc.documentElement!.queryXPath('//*[@id="content"]/div[1]/table[2]/tbody/tr/td[2]/span[6]');
  final lastChapterSelector = doc.documentElement!.queryXPath('//*[@id="content"]/div[1]/table[2]/tbody/tr/td[2]/span[4]/a');

  final name = nameSelector?.text;
  final infos = infosSelector;
  final tag = tagsSelector?.text;
  final intros = introsSelector.node!.text;
  final lastChapter = lastChapterSelector.node!.text;


  print("name: $name, infos: ${infos.map((e) => e.text).toString()}, tags: $tag, intros: $intros, lastChapter: $lastChapter");
}

Future<void> parseCatalogue () async {
  Uint8List html = File('catalogue.html').readAsBytesSync();
  String decodedBytesText = gbk_bytes.decode(html);

  dom.Document doc = parse(decodedBytesText);

  final catalogues = <Catalogues>[];
  var index = 0;


  final trs = doc.querySelectorAll("body > table > tbody > tr > td");
  for (var tr in trs) {
    final a = tr.querySelector("a");
    if (a != null) {
      catalogues[index - 1].list.add(Catalogue(
        name: a.text,
        chapterId: a.attributes['href']!,
      ));
      print(jsonEncode(Catalogue(
        name: a.text,
        chapterId: a.attributes['href']!,
      )));
    } else if(tr.className.contains("vcss")){
      catalogues.add(Catalogues(name: tr.text, list: []));
      index++;
    }
  }

}

Future<void> parseReader() async {
  Uint8List html = File('read.html').readAsBytesSync();
  String decodedBytesText = gbk_bytes.decode(html);

  dom.Document doc = parse(decodedBytesText);

  final title = doc.querySelector("#title")!.text;

  final contentSelector = doc.querySelector("#content")!;
  var contentList = <String>[];
  for( var i = 2; i < contentSelector.nodes.length; i += 4 ) {
      contentList.add(contentSelector.nodes[i].text!);
  }
  // final content = contentSelector.text;

  // print(jsonEncode(contentList));
  // 上一页
  final prevChapter = doc.documentElement!.queryXPath('//*[@id="foottext"]/a[3]');
  final nextChapter = doc.documentElement!.queryXPath('//*[@id="foottext"]/a[4]');

  final bookContent = BookContent(
    title: title,
    contents: contentList,
    prevChapter: prevChapter.node!.attributes['href']!,
    nextChapter: nextChapter.node!.attributes['href']!,
  );
  print(jsonEncode(bookContent));

  // print("title: $title, content: $content, nextChapter: ${nextChapter.node!.attributes['href']}");
}

void login() {
  Uint8List html = File('login_error.html').readAsBytesSync();
  String decodedBytesText = gbk_bytes.decode(html);

  dom.Document doc = parse(decodedBytesText);
  if (doc.querySelector("title")?.nodes[0].text == "登录成功") {

  } else {
    final blockContent = doc.querySelector(".blockcontent");
    final errorMsg = blockContent?.nodes[1].text;
  }

}

void main() async {
  login();
}
