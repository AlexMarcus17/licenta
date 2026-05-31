// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'font_type.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FontTypeAdapter extends TypeAdapter<FontType> {
  @override
  final int typeId = 0;

  @override
  FontType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FontType.defaultfont;
      case 1:
        return FontType.brush;
      case 2:
        return FontType.bubble;
      case 3:
        return FontType.cacao;
      case 4:
        return FontType.caramel;
      case 5:
        return FontType.carnival;
      case 6:
        return FontType.cartoon;
      case 7:
        return FontType.cereal;
      case 8:
        return FontType.cheese;
      case 9:
        return FontType.chips;
      case 10:
        return FontType.corn;
      case 11:
        return FontType.dessert;
      case 12:
        return FontType.garden;
      case 13:
        return FontType.giggle;
      case 14:
        return FontType.glue;
      case 15:
        return FontType.jelly;
      case 16:
        return FontType.lobster;
      case 17:
        return FontType.magical;
      case 18:
        return FontType.milk;
      case 19:
        return FontType.morning;
      case 20:
        return FontType.pancake;
      case 21:
        return FontType.peace;
      case 22:
        return FontType.playball;
      case 23:
        return FontType.shiny;
      case 24:
        return FontType.stone;
      case 25:
        return FontType.trivia;
      case 26:
        return FontType.water;
      default:
        return FontType.defaultfont;
    }
  }

  @override
  void write(BinaryWriter writer, FontType obj) {
    switch (obj) {
      case FontType.defaultfont:
        writer.writeByte(0);
        break;
      case FontType.brush:
        writer.writeByte(1);
        break;
      case FontType.bubble:
        writer.writeByte(2);
        break;
      case FontType.cacao:
        writer.writeByte(3);
        break;
      case FontType.caramel:
        writer.writeByte(4);
        break;
      case FontType.carnival:
        writer.writeByte(5);
        break;
      case FontType.cartoon:
        writer.writeByte(6);
        break;
      case FontType.cereal:
        writer.writeByte(7);
        break;
      case FontType.cheese:
        writer.writeByte(8);
        break;
      case FontType.chips:
        writer.writeByte(9);
        break;
      case FontType.corn:
        writer.writeByte(10);
        break;
      case FontType.dessert:
        writer.writeByte(11);
        break;
      case FontType.garden:
        writer.writeByte(12);
        break;
      case FontType.giggle:
        writer.writeByte(13);
        break;
      case FontType.glue:
        writer.writeByte(14);
        break;
      case FontType.jelly:
        writer.writeByte(15);
        break;
      case FontType.lobster:
        writer.writeByte(16);
        break;
      case FontType.magical:
        writer.writeByte(17);
        break;
      case FontType.milk:
        writer.writeByte(18);
        break;
      case FontType.morning:
        writer.writeByte(19);
        break;
      case FontType.pancake:
        writer.writeByte(20);
        break;
      case FontType.peace:
        writer.writeByte(21);
        break;
      case FontType.playball:
        writer.writeByte(22);
        break;
      case FontType.shiny:
        writer.writeByte(23);
        break;
      case FontType.stone:
        writer.writeByte(24);
        break;
      case FontType.trivia:
        writer.writeByte(25);
        break;
      case FontType.water:
        writer.writeByte(26);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FontTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
