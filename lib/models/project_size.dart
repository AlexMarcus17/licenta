import 'package:hive/hive.dart';

part 'project_size.g.dart';

@HiveType(typeId: 4)
class Size {
  @HiveField(0)
  final double width;
  @HiveField(1)
  final double height;

  const Size({
    required this.width,
    required this.height,
  });

  Size copyWith({
    double? width,
    double? height,
  }) {
    return Size(
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
    };
  }

  factory Size.fromJson(Map<String, dynamic> json) {
    return Size(
      width: json['width']?.toDouble() ?? 0.0,
      height: json['height']?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Size && other.width == width && other.height == height;
  }

  @override
  int get hashCode => width.hashCode ^ height.hashCode;

  @override
  String toString() => 'Size(width: $width, height: $height)';
}
