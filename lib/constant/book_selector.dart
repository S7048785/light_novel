// class BookSelectors {
//   static const String today_element_a = '#right > div:nth-child(1) > div.blockcontent > ul > li > a';
//   static const String month_element_a = '#right > div:nth-child(2) > div.blockcontent > ul > li > a';
//   static const String recent_element_a = '#right > div:nth-child(3) > div.blockcontent > ul > li > a';
// }

import 'package:light_novel/models/book.dart';

final bookTabs = {
  'today': [
    BookItemSimple.fromJson({
      "id": "3057",
      "name": "败北女角太多了！(败犬女主太多了！)",
      "pic_url": "http://img.wenku8.com/image/3/3057/3057s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2580",
      "name": "关于我在无意间被隔壁的天使变成废柴这件事(关于邻家的天使大人不知不觉把我惯成了废人这档子事)",
      "pic_url": "http://img.wenku8.com/image/2/2580/2580s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4163",
      "name": "我成为了解决剧情需求的皇女角色",
      "pic_url": "http://img.wenku8.com/image/4/4163/4163s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2469",
      "name": "浅草鬼妻日记",
      "pic_url": "http://img.wenku8.com/image/2/2469/2469s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4116",
      "name": "把喜欢的女生收作女仆后，她居然在我的房间里偷偷地搞些什么",
      "pic_url": "http://img.wenku8.com/image/4/4116/4116s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4162",
      "name": "妖精的物理学―PHysics PHenomenon PHantom―",
      "pic_url": "http://img.wenku8.com/image/4/4162/4162s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2728",
      "name": "创约 魔法禁书目录",
      "pic_url": "http://img.wenku8.com/image/2/2728/2728s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4164",
      "name": "实况：监禁偶像",
      "pic_url": "http://img.wenku8.com/image/4/4164/4164s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1508",
      "name": "在地下城寻求邂逅是否搞错了什么(期待在地下城邂逅有错吗)",
      "pic_url": "http://img.wenku8.com/image/1/1508/1508s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1973",
      "name": "欢迎来到实力至上主义的教室",
      "pic_url": "http://img.wenku8.com/image/1/1973/1973s.jpg",
    }),
  ],
  'month': [
    BookItemSimple.fromJson({
      "id": "3057",
      "name": "败北女角太多了！(败犬女主太多了！)",
      "pic_url": "http://img.wenku8.com/image/3/3057/3057s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2580",
      "name": "关于我在无意间被隔壁的天使变成废柴这件事(关于邻家的天使大人不知不觉把我惯成了废人这档子事)",
      "pic_url": "http://img.wenku8.com/image/2/2580/2580s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4116",
      "name": "把喜欢的女生收作女仆后，她居然在我的房间里偷偷地搞些什么",
      "pic_url": "http://img.wenku8.com/image/4/4116/4116s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1508",
      "name": "在地下城寻求邂逅是否搞错了什么(期待在地下城邂逅有错吗)",
      "pic_url": "http://img.wenku8.com/image/1/1508/1508s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1973",
      "name": "欢迎来到实力至上主义的教室",
      "pic_url": "http://img.wenku8.com/image/1/1973/1973s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4027",
      "name": "地狱模式～喜欢挑战特殊成就的玩家在废设定的异世界成为无双～",
      "pic_url": "http://img.wenku8.com/image/4/4027/4027s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4031",
      "name": "用催眠APP打造梦幻后宫生活",
      "pic_url": "http://img.wenku8.com/image/4/4031/4031s.jpg",
    }),
  ],
  'recent': [
    BookItemSimple.fromJson({
      "id": "1973",
      "name": "欢迎来到实力至上主义的教室",
      "pic_url": "http://img.wenku8.com/image/1/1973/1973s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1213",
      "name": "果然我的青春恋爱喜剧搞错了(我的青春恋爱物语果然有问题)",
      "pic_url": "http://img.wenku8.com/image/1/1213/1213s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2580",
      "name": "关于我在无意间被隔壁的天使变成废柴这件事(关于邻家的天使大人不知不觉把我惯成了废人这档子事)",
      "pic_url": "http://img.wenku8.com/image/2/2580/2580s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1787",
      "name": "关于我转生变成史莱姆这档事(关于我转生成为史莱姆的那件事)",
      "pic_url": "http://img.wenku8.com/image/1/1787/1787s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1269",
      "name": "游戏人生No game No life",
      "pic_url": "http://img.wenku8.com/image/1/1269/1269s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "3057",
      "name": "败北女角太多了！(败犬女主太多了！)",
      "pic_url": "http://img.wenku8.com/image/3/3057/3057s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "1508",
      "name": "在地下城寻求邂逅是否搞错了什么(期待在地下城邂逅有错吗)",
      "pic_url": "http://img.wenku8.com/image/1/1508/1508s.jpg",
    }),
  ],
};

final HomeBookCenter bookCenter = HomeBookCenter(
  newSeries: [
    BookItemSimple.fromJson({
      "id": "3566",
      "name": "判处勇者刑 惩罚勇者9004队刑务纪录",
      "pic_url": "http://img.wenku8.com/image/3/3566/3566s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "3629",
      "name": "魔术师库诺看得见一切",
      "pic_url": "http://img.wenku8.com/image/3/3629/3629s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "347",
      "name": "Fate Strange Fake",
      "pic_url": "http://img.wenku8.com/image/0/347/347s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "3905",
      "name": "安逸领主的愉快领地防卫",
      "pic_url": "http://img.wenku8.com/image/3/3905/3905s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "3453",
      "name": "靠死亡游戏混饭吃。(以死亡游戏为生。)",
      "pic_url": "http://img.wenku8.com/image/3/3453/3453s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2934",
      "name": "贵族转生～得天眷顾一出生就获得最强力量～",
      "pic_url": "http://img.wenku8.com/image/2/2934/2934s.jpg",
    }),
  ],
  newBook: [
    BookItemSimple.fromJson({
      "id": "4138",
      "name": "我受欢迎只是误会一场～被推的美少女们团团包围～",
      "pic_url": "http://img.wenku8.com/image/4/4138/4138s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4150",
      "name": "只有我知道我们的清纯系班长曾经是个中二病偶像",
      "pic_url": "http://img.wenku8.com/image/4/4150/4150s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4153",
      "name": "就算是你的老师，也能成为女主角吗？",
      "pic_url": "http://img.wenku8.com/image/4/4153/4153s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4091",
      "name": "流放千金的异世界露营车慢活之旅",
      "pic_url": "http://img.wenku8.com/image/4/4091/4091s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4152",
      "name": "行至车站7分钟·1DK。附JD与JK",
      "pic_url": "http://img.wenku8.com/image/4/4152/4152s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "4098",
      "name": "身为女仆这是当然的。～遭受诬陷的万能女仆决定踏上旅途～",
      "pic_url": "http://img.wenku8.com/image/4/4098/4098s.jpg",
    }),
  ],
  weekRecommend: [
    BookItemSimple.fromJson({
      "id": "1",
      "name": "文学少女",
      "pic_url": "http://img.wenku8.com/image/0/1/1s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2883",
      "name": "义妹生活",
      "pic_url": "http://img.wenku8.com/image/2/2883/2883s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "3710",
      "name": "邻座的高岭之花似乎是我前世的妻子。今生好像也超喜欢我。",
      "pic_url": "http://img.wenku8.com/image/3/3710/3710s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "2428",
      "name": "小书痴的下克上～为了成为图书管理员不择手段～",
      "pic_url": "http://img.wenku8.com/image/2/2428/2428s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "3271",
      "name": "田中家全员转生",
      "pic_url": "http://img.wenku8.com/image/3/3271/3271s.jpg",
    }),
    BookItemSimple.fromJson({
      "id": "3629",
      "name": "魔术师库诺看得见一切",
      "pic_url": "http://img.wenku8.com/image/3/3629/3629s.jpg",
    }),
  ],
);

final bookUpdated = [
  BookItemSimple.fromJson({"id": "4164", "name": "实况：监禁偶像", "pic_url": "http://img.wenku8.com/image/4/4164/4164s.jpg", "last_chapter_name": "插图"}),
  BookItemSimple.fromJson({"id": "64", "name": "少年阴阳师", "pic_url": "http://img.wenku8.com/image/0/64/64s.jpg", "last_chapter_name": "插图"}),
  BookItemSimple.fromJson({"id": "3856", "name": "能够率直说出喜欢的女生无双", "pic_url": "http://img.wenku8.com/image/3/3856/3856s.jpg", "last_chapter_name": "插图"}),
  BookItemSimple.fromJson({"id": "4116", "name": "把喜欢的女生收作女仆后，她居然在我的房间里偷偷地搞些什么", "pic_url": "http://img.wenku8.com/image/4/4116/4116s.jpg", "last_chapter_name": "第11话 女仆小姐的疑心很重"}),
  BookItemSimple.fromJson({"id": "2469", "name": "浅草鬼妻日记", "pic_url": "http://img.wenku8.com/image/2/2469/2469s.jpg", "last_chapter_name": "插图"})
];

/**
 * [{"id":"4164","name":"实况：监禁偶像","pic_url":"http://img.wenku8.com/image/4/4164/4164s.jpg","last_chapter_name":"插图"},{"id":"64","name":"少年阴阳师","pic_url":"http://img.wenku8.com/image/0/64/64s.jpg","last_chapter_name":"插图"},{"id":"3856","name":"能够率直说出喜欢的女生无双","pic_url":"http://img.wenku8.com/image/3/3856/3856s.jpg","last_chapter_name":"插图"},{"id":"4116","name":"把喜欢的女生收作女仆后，她居然在我的房间里偷偷地搞些什么","pic_url":"http://img.wenku8.com/image/4/4116/4116s.jpg","last_chapter_name":"第11话 女仆小姐的疑心很重"},{"id":"2469","name":"浅草鬼妻日记","pic_url":"http://img.wenku8.com/image/2/2469/2469s.jpg","last_chapter_name":"插图"},{"id":"4163","name":"我成为了解决剧情需求的皇女角色","pic_url":"http://img.wenku8.com/image/4/4163/4163s.jpg","last_chapter_name":"特典\n                奥克塔维娅和BL的每一天，以及某一幕"},{"id":"4162","name":"妖精的物理学―PHysics PHenomenon PHantom―","pic_url":"http://img.wenku8.com/image/4/4162/4162s.jpg","last_chapter_name":"序章 神户重力反转 ——Reverse city——"},{"id":"2728","name":"创约\n                魔法禁书目录","pic_url":"http://img.wenku8.com/image/2/2728/2728s.jpg","last_chapter_name":"插图"},{"id":"855","name":"不吉波普系列","pic_url":"http://img.wenku8.com/image/0/855/855s.jpg","last_chapter_name":"《竹泡会谈》电击BUNKOYOMI"},{"id":"4109","name":"崩坏世界的魔杖匠人","pic_url":"http://img.wenku8.com/image/4/4109/4109s.jpg","last_chapter_name":"【仪式魔法十三祭具】"},{"id":"4152","name":"行至车站7分钟·1DK。附JD与JK","pic_url":"http://img.wenku8.com/image/4/4152/4152s.jpg","last_chapter_name":"第一话\n                说曹操曹操到"},{"id":"4161","name":"＃和柚莉爱捉迷藏","pic_url":"http://img.wenku8.com/image/4/4161/4161s.jpg","last_chapter_name":"插图"},{"id":"2580","name":"关于我在无意间被隔壁的天使变成废柴这件事(关于邻家的天使大人不知不觉把我惯成了废人这档子事)","pic_url":"http://img.wenku8.com/image/2/2580/2580s.jpg","last_chapter_name":"BOOK☆WALKER特典 说不定是一记好球"},{"id":"3533","name":"乐园杀手","pic_url":"http://img.wenku8.com/image/3/3533/3533s.jpg","last_chapter_name":"间章 I"},{"id":"1885","name":"绝对城学长的妖怪学讲座","pic_url":"http://img.wenku8.com/image/1/1885/1885s.jpg","last_chapter_name":"三章 钓瓶下"}]
 */