// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:licenta_ubb/models/models.dart';
import 'package:licenta_ubb/widgets/draggable_text.dart';
import 'package:licenta_ubb/widgets/draggable_watermark.dart';

class ModelConverters {
  static ProjectTextItem textItemToProjectTextItem(TextItem textItem) {
    final fontWeightIndex =
        _fontWeightToIndex(textItem.style.fontWeight ?? FontWeight.normal);
    final textAlignIndex = _textAlignToIndex(textItem.textAlign);

    return ProjectTextItem(
      id: textItem.id!,
      text: textItem.text,
      position: Position.fromOffset(textItem.position),
      rotation: textItem.rotation,
      colorValue: textItem.style.color?.value ?? Colors.white.value,
      fontSize: textItem.style.fontSize ?? 24.0,
      fontWeight: fontWeightIndex,
      fontFamily: textItem.style.fontFamily ?? 'Default',
      textAlign: textAlignIndex,
      startTimeMilliseconds: textItem.startTimeMilliseconds,
      endTimeMilliseconds: textItem.endTimeMilliseconds,
    );
  }

  static TextItem projectTextItemToTextItem(ProjectTextItem projectTextItem) {
    final fontWeight = _indexToFontWeight(projectTextItem.fontWeight);
    final textAlign = _indexToTextAlign(projectTextItem.textAlign);

    return TextItem(
      id: projectTextItem.id,
      text: projectTextItem.text,
      position: projectTextItem.position.toOffset(),
      rotation: projectTextItem.rotation,
      style: TextStyle(
        color: Color(projectTextItem.colorValue),
        fontSize: projectTextItem.fontSize,
        fontWeight: fontWeight,
        fontFamily: projectTextItem.fontFamily == 'Default'
            ? null
            : projectTextItem.fontFamily,
        shadows: const [
          Shadow(
            offset: Offset(1, 1),
            blurRadius: 3,
            color: Colors.black,
          ),
        ],
      ),
      textAlign: textAlign,
      startTimeMilliseconds: projectTextItem.startTimeMilliseconds,
      endTimeMilliseconds: projectTextItem.endTimeMilliseconds,
    );
  }

  static ProjectWatermarkItem watermarkItemToProjectWatermarkItem(
      WatermarkItem watermarkItem) {
    return ProjectWatermarkItem(
      id: watermarkItem.id!,
      imagePath: watermarkItem.imagePath,
      position: Position.fromOffset(watermarkItem.position),
      rotation: watermarkItem.rotation,
      scale: watermarkItem.scale,
      isCustom: watermarkItem.isCustom,
    );
  }

  static WatermarkItem projectWatermarkItemToWatermarkItem(
      ProjectWatermarkItem projectWatermarkItem) {
    return WatermarkItem(
      id: projectWatermarkItem.id,
      imagePath: projectWatermarkItem.imagePath,
      position: projectWatermarkItem.position.toOffset(),
      rotation: projectWatermarkItem.rotation,
      scale: projectWatermarkItem.scale,
      isCustom: projectWatermarkItem.isCustom,
    );
  }

  static int _fontWeightToIndex(FontWeight fontWeight) {
    const weights = [
      FontWeight.w100,
      FontWeight.w200,
      FontWeight.w300,
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
      FontWeight.w800,
      FontWeight.w900,
    ];
    return weights.indexOf(fontWeight);
  }

  static FontWeight _indexToFontWeight(int index) {
    const weights = [
      FontWeight.w100,
      FontWeight.w200,
      FontWeight.w300,
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
      FontWeight.w800,
      FontWeight.w900,
    ];
    if (index >= 0 && index < weights.length) {
      return weights[index];
    }
    return FontWeight.normal;
  }

  static int _textAlignToIndex(TextAlign textAlign) {
    const aligns = [
      TextAlign.left,
      TextAlign.right,
      TextAlign.center,
      TextAlign.justify,
      TextAlign.start,
      TextAlign.end,
    ];
    return aligns.indexOf(textAlign);
  }

  static TextAlign _indexToTextAlign(int index) {
    const aligns = [
      TextAlign.left,
      TextAlign.right,
      TextAlign.center,
      TextAlign.justify,
      TextAlign.start,
      TextAlign.end,
    ];
    if (index >= 0 && index < aligns.length) {
      return aligns[index];
    }
    return TextAlign.center;
  }

  static List<ProjectTextItem> textItemsToProjectTextItems(
      List<TextItem> textItems) {
    return textItems.map((item) => textItemToProjectTextItem(item)).toList();
  }

  static List<TextItem> projectTextItemsToTextItems(
      List<ProjectTextItem> projectTextItems) {
    return projectTextItems
        .map((item) => projectTextItemToTextItem(item))
        .toList();
  }

  static List<ProjectWatermarkItem> watermarkItemsToProjectWatermarkItems(
      List<WatermarkItem> watermarkItems) {
    return watermarkItems
        .map((item) => watermarkItemToProjectWatermarkItem(item))
        .toList();
  }

  static List<WatermarkItem> projectWatermarkItemsToWatermarkItems(
      List<ProjectWatermarkItem> projectWatermarkItems) {
    return projectWatermarkItems
        .map((item) => projectWatermarkItemToWatermarkItem(item))
        .toList();
  }
}
