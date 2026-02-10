import 'package:hive/hive.dart';

part 'favorite_item.g.dart';

@HiveType(typeId: 1)
class FavoriteItem {
  @HiveField(0)
  String bookId;

  @HiveField(1)
  String bookName;

  @HiveField(2)
  String author;

  @HiveField(3)
  String picUrl;

  @HiveField(4)
  int timestamp;

  FavoriteItem({
    required this.bookId,
    required this.bookName,
    required this.author,
    required this.picUrl,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'bookId': bookId,
        'bookName': bookName,
        'author': author,
        'picUrl': picUrl,
        'timestamp': timestamp,
      };

  factory FavoriteItem.fromJson(Map<String, dynamic> json) => FavoriteItem(
        bookId: json['bookId'],
        bookName: json['bookName'],
        author: json['author'],
        picUrl: json['picUrl'],
        timestamp: json['timestamp'],
      );
}
