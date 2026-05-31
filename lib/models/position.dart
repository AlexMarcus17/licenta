import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'position.g.dart';

@HiveType(typeId: 3)
class Position {
  @HiveField(0)
  final double x;
  @HiveField(1)
  final double y;

  const Position({
    required this.x,
    required this.y,
  });

  Position copyWith({
    double? x,
    double? y,
  }) {
    return Position(
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }

  Offset toOffset() => Offset(x, y);

  Position.fromOffset(Offset offset)
      : x = offset.dx,
        y = offset.dy;

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
    };
  }

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      x: json['x']?.toDouble() ?? 0.0,
      y: json['y']?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.x == x && other.y == y;
  }

  @override
  int get hashCode => x.hashCode ^ y.hashCode;

  @override
  String toString() => 'Position(x: $x, y: $y)';
}
