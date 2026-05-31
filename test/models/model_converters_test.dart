import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/models/model_converters.dart';
import 'package:licenta_ubb/models/position.dart';
import 'package:licenta_ubb/models/project_text_item.dart';
import 'package:licenta_ubb/widgets/draggable_text.dart';
import 'package:licenta_ubb/widgets/draggable_watermark.dart';

void main() {
  group('ModelConverters text round-trip', () {
    test('preserves text fields through conversion', () {
      final textItem = TextItem(
        id: 't1',
        text: 'Hello',
        position: const Offset(50, 60),
        rotation: 0.5,
        style: const TextStyle(
          color: Colors.red,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          fontFamily: 'Arial',
        ),
        textAlign: TextAlign.center,
        startTimeMilliseconds: 1000,
        endTimeMilliseconds: 5000,
      );

      final projectItem = ModelConverters.textItemToProjectTextItem(textItem);
      expect(projectItem.id, 't1');
      expect(projectItem.text, 'Hello');
      expect(projectItem.position, const Position(x: 50, y: 60));
      expect(projectItem.rotation, 0.5);
      expect(projectItem.fontSize, 18);
      expect(projectItem.startTimeMilliseconds, 1000);
      expect(projectItem.endTimeMilliseconds, 5000);

      final restored = ModelConverters.projectTextItemToTextItem(projectItem);
      expect(restored.id, textItem.id);
      expect(restored.text, textItem.text);
      expect(restored.position, textItem.position);
      expect(restored.rotation, textItem.rotation);
      expect(restored.textAlign, textItem.textAlign);
      expect(restored.startTimeMilliseconds, textItem.startTimeMilliseconds);
      expect(restored.endTimeMilliseconds, textItem.endTimeMilliseconds);
      expect(restored.style.fontSize, textItem.style.fontSize);
      expect(restored.style.fontWeight, textItem.style.fontWeight);
    });

    test('uses defaults when style fields are null', () {
      final textItem = TextItem(
        id: 't2',
        text: 'Hi',
        position: Offset.zero,
        style: const TextStyle(),
        textAlign: TextAlign.left,
      );

      final projectItem = ModelConverters.textItemToProjectTextItem(textItem);
      expect(projectItem.fontFamily, 'Default');
      expect(projectItem.fontSize, 24.0);
      expect(projectItem.fontWeight, 3);
    });
  });

  group('ModelConverters watermark round-trip', () {
    test('preserves watermark fields', () {
      final watermark = WatermarkItem(
        id: 'w1',
        imagePath: '/img.png',
        position: const Offset(20, 30),
        rotation: 1.0,
        scale: 1.5,
        isCustom: true,
      );

      final projectItem =
          ModelConverters.watermarkItemToProjectWatermarkItem(watermark);
      expect(projectItem.id, 'w1');
      expect(projectItem.imagePath, '/img.png');
      expect(projectItem.position, const Position(x: 20, y: 30));
      expect(projectItem.scale, 1.5);
      expect(projectItem.isCustom, isTrue);

      final restored =
          ModelConverters.projectWatermarkItemToWatermarkItem(projectItem);
      expect(restored.id, watermark.id);
      expect(restored.imagePath, watermark.imagePath);
      expect(restored.position, watermark.position);
      expect(restored.rotation, watermark.rotation);
      expect(restored.scale, watermark.scale);
      expect(restored.isCustom, watermark.isCustom);
    });
  });

  group('ModelConverters list helpers', () {
    test('textItemsToProjectTextItems maps all items', () {
      final items = [
        TextItem(
          id: 'a',
          text: 'A',
          position: Offset.zero,
          style: const TextStyle(),
          textAlign: TextAlign.center,
        ),
      ];
      final result = ModelConverters.textItemsToProjectTextItems(items);
      expect(result.length, 1);
      expect(result.first.id, 'a');
    });

    test('projectTextItemsToTextItems maps all items', () {
      final items = [
        const ProjectTextItem(
          id: 'b',
          text: 'B',
          position: Position(x: 0, y: 0),
          colorValue: 0,
          fontSize: 12,
          fontWeight: 3,
          fontFamily: 'Default',
          textAlign: 2,
        ),
      ];
      final result = ModelConverters.projectTextItemsToTextItems(items);
      expect(result.length, 1);
      expect(result.first.id, 'b');
    });
  });
}
