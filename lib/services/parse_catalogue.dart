import 'package:gbk_codec/gbk_codec.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';

import '../models/book.dart';
import '../utils/request.dart';

class ParseCatalogue {
  // 发送请求
  static Future<List<Catalogue2>> request(String bookId) async {
    var response = await dioRequest.get("/novel/${bookId.length <= 3 ? 0 : bookId.substring(0, 1)}/$bookId/index.htm");
    String htmlString = gbk_bytes.decode(response.data);

    return parseHtml(htmlString, bookId);
  }

  static Future<List<Catalogue2>> parseHtml(String htmlString, String bookId) async {

    dom.Document doc = parse(htmlString);

    final catalogues = <Catalogue2>[];
    var index = 0;

    final trs = doc.querySelectorAll("body > table > tbody > tr > td");
    for (var tr in trs) {
      final a = tr.querySelector("a");
      if (a != null) {
        catalogues.add(Catalogue2(
          name: a.text,
          chapterId: a.attributes['href']!,
        ));
      } else if (tr.className.contains("vcss")) {
        catalogues.add(Catalogue2(
          name: tr.text,
          chapterId: null,
        ));
      }
      // if (a != null) {
      //   catalogues[index - 1].list.add(Catalogue(
      //     name: a.text,
      //     chapterId: a.attributes['href']!,
      //   ));
      // } else if(tr.className.contains("vcss")){
      //   catalogues.add(Catalogues(name: tr.text, list: []));
      //   index++;
      // }
    }

    return catalogues;
  }

}