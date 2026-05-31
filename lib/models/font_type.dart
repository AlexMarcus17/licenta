import 'package:hive/hive.dart';

part 'font_type.g.dart';

@HiveType(typeId: 0)
enum FontType {
  @HiveField(0)
  defaultfont,
  @HiveField(1)
  brush,
  @HiveField(2)
  bubble,
  @HiveField(3)
  cacao,
  @HiveField(4)
  caramel,
  @HiveField(5)
  carnival,
  @HiveField(6)
  cartoon,
  @HiveField(7)
  cereal,
  @HiveField(8)
  cheese,
  @HiveField(9)
  chips,
  @HiveField(10)
  corn,
  @HiveField(11)
  dessert,
  @HiveField(12)
  garden,
  @HiveField(13)
  giggle,
  @HiveField(14)
  glue,
  @HiveField(15)
  jelly,
  @HiveField(16)
  lobster,
  @HiveField(17)
  magical,
  @HiveField(18)
  milk,
  @HiveField(19)
  morning,
  @HiveField(20)
  pancake,
  @HiveField(21)
  peace,
  @HiveField(22)
  playball,
  @HiveField(23)
  shiny,
  @HiveField(24)
  stone,
  @HiveField(25)
  trivia,
  @HiveField(26)
  water,
}
