import 'package:hive/hive.dart';

part 'history_item.g.dart';

@HiveType(typeId: 0)
class HistoryItem {
  @HiveField(0)
  String bookId;

  @HiveField(1)
  String bookName;

  @HiveField(2)
  String picUrl;

  @HiveField(3)
  String lastChapterName;

  @HiveField(4)
  int timestamp;

  HistoryItem({
    required this.bookId,
    required this.bookName,
    required this.picUrl,
    this.lastChapterName = '',
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'bookId': bookId,
        'bookName': bookName,
        'picUrl': picUrl,
        'lastChapterName': lastChapterName,
        'timestamp': timestamp,
      };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        bookId: json['bookId'],
        bookName: json['bookName'],
        picUrl: json['picUrl'],
        lastChapterName: json['lastChapterName'] ?? '',
        timestamp: json['timestamp'],
      );
}
