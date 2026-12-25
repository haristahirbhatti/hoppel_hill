enum RoomItemType {
  bed,
  bowl,
  plant,
  ball,
  rug,
  lamp,
  carrotPlush,
}

class PlacedRoomItem {
  final String id;
  final RoomItemType type;
  /// Normalized position inside the room canvas (0.0..1.0)
  final double x;
  final double y;

  const PlacedRoomItem({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
  });

  PlacedRoomItem copyWith({double? x, double? y}) {
    return PlacedRoomItem(
      id: id,
      type: type,
      x: (x ?? this.x).clamp(0.08, 0.92),
      y: (y ?? this.y).clamp(0.18, 0.88),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'x': x,
        'y': y,
      };

  factory PlacedRoomItem.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'bed';
    final type = RoomItemType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => RoomItemType.bed,
    );
    return PlacedRoomItem(
      id: json['id'] as String? ?? '${type.name}_0',
      type: type,
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.6,
    );
  }
}
