import 'package:hive_flutter/hive_flutter.dart';
import 'package:licenta_ubb/models/font_type.dart';
import 'package:licenta_ubb/models/position.dart';
import 'package:licenta_ubb/models/project.dart';
import 'package:licenta_ubb/models/project_sound.dart';
import 'package:licenta_ubb/models/project_size.dart';
import 'package:licenta_ubb/models/project_watermark_item.dart';
import 'package:licenta_ubb/models/project_text_item.dart';

void registerHiveAdapters() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(FontTypeAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(PositionAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(SizeAdapter());
  }
  if (!Hive.isAdapterRegistered(5)) {
    Hive.registerAdapter(ProjectTextItemAdapter());
  }
  if (!Hive.isAdapterRegistered(6)) {
    Hive.registerAdapter(ProjectWatermarkItemAdapter());
  }
  if (!Hive.isAdapterRegistered(7)) {
    Hive.registerAdapter(ProjectSoundAdapter());
  }
  if (!Hive.isAdapterRegistered(8)) {
    Hive.registerAdapter(ProjectAdapter());
  }
}
