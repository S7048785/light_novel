class BookItemSimple {
  String id;
  String name;
  String picUrl;
  String? lastChapterName;

  BookItemSimple({
    required this.id,
    required this.name,
    required this.picUrl,
    this.lastChapterName,
  });

  factory BookItemSimple.fromJson(Map<String, dynamic> json) => BookItemSimple(
    id: json['id'],
    name: json['name'],
    picUrl: json['pic_url'],
    lastChapterName: json['last_chapter_name'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'pic_url': picUrl,
    'last_chapter_name': lastChapterName,
  };
}

class HomeBookTab {
  List<BookItemSimple> today;
  List<BookItemSimple> hot;
  List<BookItemSimple> newBook;

  HomeBookTab({
    required this.today,
    required this.hot,
    required this.newBook,
  });
}

class HomeBookCenter {
  List<BookItemSimple> newSeries;
  List<BookItemSimple> newBook;
  List<BookItemSimple> weekRecommend;

  HomeBookCenter({
    required this.newSeries,
    required this.newBook,
    required this.weekRecommend,
  });
}

class BookDetail {
  String name;
  String author;
  String lastChapter;
  String lastUpdatedTime;
  String wordCount;
  String intro;
  String status;
  String tags;
  String picUrl;

  BookDetail({
    required this.name,
    required this.author,
    required this.lastChapter,
    required this.lastUpdatedTime,
    required this.wordCount,
    required this.intro,
    required this.status,
    required this.tags,
    required this.picUrl,
  });

  factory BookDetail.fromJson(Map<String, dynamic> json) => BookDetail(
    name: json['name'],
    author: json['author'],
    lastChapter: json['lastChapter'],
    lastUpdatedTime: json['lastUpdatedTime'],
    wordCount: json['wordCount'],
    intro: json['intro'],
    status: json['status'],
    tags: json['tags'],
    picUrl: json['picUrl'],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'author': author,
    'lastChapter': lastChapter,
    'lastUpdatedTime': lastUpdatedTime,
    'wordCount': wordCount,
    'intro': intro,
    'status': status,
    'tags': tags,
    'picUrl': picUrl,
  };
}

class Catalogues {
  String name;
  List<Catalogue> list;

  Catalogues({
    required this.name,
    required this.list,
  });

  factory Catalogues.fromJson(Map<String, dynamic> json) => Catalogues(
    name: json['name'],
    list: (json['list'] as List).map((e) => Catalogue.fromJson(e)).toList(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'list': list.map((e) => e.toJson()),
  };
}

class Catalogue {
  String name;
  String chapterId;

  Catalogue({ required this.name, required this.chapterId});

  factory Catalogue.fromJson(Map<String, dynamic> json) => Catalogue(
    name: json['name'],
    chapterId: json['chapterId'],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'chapterId': chapterId,
  };
}

class Catalogue2 {
  String name;
  String? chapterId;

  Catalogue2({ required this.name, this.chapterId});

  factory Catalogue2.fromJson(Map<String, dynamic> json) => Catalogue2(
    name: json['name'],
    chapterId: json['chapterId'],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'chapterId': chapterId,
  };
}

class BookContent {
  String title;
  List<String> contents;
  String prevChapter;
  String nextChapter;

  BookContent({
    required this.title,
    required this.contents,
    required this.prevChapter,
    required this.nextChapter,
  });

  factory BookContent.fromJson(Map<String, dynamic> json) => BookContent(
    title: json['title'],
    contents: json['content'],
    prevChapter: json['prevChapter'],
    nextChapter: json['nextChapter'],
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'content': contents,
    'prevChapter': prevChapter,
    'nextChapter': nextChapter,
  };
}
