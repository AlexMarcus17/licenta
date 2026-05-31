import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/models/position.dart';
import 'package:licenta_ubb/models/project.dart';
import 'package:licenta_ubb/models/project_text_item.dart';
import 'package:licenta_ubb/models/project_watermark_item.dart';

Project _baseProject({
  List<ProjectTextItem> texts = const [],
  List<ProjectWatermarkItem> watermarks = const [],
}) {
  return Project(
    id: 'p1',
    name: 'Test',
    videoPath: '/video.mp4',
    texts: texts,
    watermarks: watermarks,
    createdAt: DateTime(2024, 6, 1),
    updatedAt: DateTime(2024, 6, 1),
  );
}

ProjectTextItem _sampleText(String id) {
  return ProjectTextItem(
    id: id,
    text: 'Text $id',
    position: const Position(x: 0, y: 0),
    colorValue: 0xFFFFFFFF,
    fontSize: 24,
    fontWeight: 6,
    fontFamily: 'Default',
    textAlign: 2,
  );
}

ProjectWatermarkItem _sampleWatermark(String id) {
  return ProjectWatermarkItem(
    id: id,
    imagePath: '/wm.png',
    position: const Position(x: 10, y: 10),
  );
}

void main() {
  group('Project text helpers', () {
    test('addText appends item', () {
      final project = _baseProject();
      final updated = project.addText(_sampleText('t1'));
      expect(updated.texts.length, 1);
      expect(updated.texts.first.id, 't1');
    });

    test('removeText removes by id', () {
      final project =
          _baseProject(texts: [_sampleText('t1'), _sampleText('t2')]);
      final updated = project.removeText('t1');
      expect(updated.texts.length, 1);
      expect(updated.texts.first.id, 't2');
    });

    test('updateText replaces matching id', () {
      final project = _baseProject(texts: [_sampleText('t1')]);
      final updated = project.updateText(
        _sampleText('t1').copyWith(text: 'Changed'),
      );
      expect(updated.texts.single.text, 'Changed');
    });
  });

  group('Project watermark helpers', () {
    test('addWatermark appends item', () {
      final project = _baseProject();
      final updated = project.addWatermark(_sampleWatermark('w1'));
      expect(updated.watermarks.length, 1);
      expect(updated.watermarks.first.id, 'w1');
    });

    test('removeWatermark removes by id', () {
      final project = _baseProject(
        watermarks: [_sampleWatermark('w1'), _sampleWatermark('w2')],
      );
      final updated = project.removeWatermark('w1');
      expect(updated.watermarks.length, 1);
      expect(updated.watermarks.first.id, 'w2');
    });

    test('updateWatermark replaces matching id', () {
      final project = _baseProject(watermarks: [_sampleWatermark('w1')]);
      final updated = project.updateWatermark(
        _sampleWatermark('w1').copyWith(scale: 2.0),
      );
      expect(updated.watermarks.single.scale, 2.0);
    });
  });

  group('Project.copyWith', () {
    test('preserves unspecified fields', () {
      final project = _baseProject();
      final updated = project.copyWith(name: 'Renamed');
      expect(updated.name, 'Renamed');
      expect(updated.id, project.id);
      expect(updated.videoPath, project.videoPath);
    });
  });

  group('Project.fromJson', () {
    test('parses core fields and empty lists', () {
      final project = Project.fromJson({
        'id': 'abc',
        'name': 'My video',
        'videoPath': '/v.mp4',
        'playbackSpeed': 1.5,
        'createdAt': '2024-01-15T10:00:00.000',
        'updatedAt': '2024-01-16T12:00:00.000',
      });
      expect(project.id, 'abc');
      expect(project.name, 'My video');
      expect(project.playbackSpeed, 1.5);
      expect(project.texts, isEmpty);
      expect(project.watermarks, isEmpty);
      expect(project.sound, isNull);
    });
  });
}
