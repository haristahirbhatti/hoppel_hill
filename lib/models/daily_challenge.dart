enum DailyTaskKind {
  feedAnyPet,
  batheAnyPet,
  sleepAnyPet,
  catchCarrots,
  decorateRoom,
}

enum StickerType {
  goldenBone,
  pinkButterfly,
  rainbowStar,
  happyCarrot,
  cozyMoon,
  sunnyFlower,
}

class DailyTask {
  final DailyTaskKind kind;
  final int target;
  final int progress;
  final StickerType reward;
  final bool claimed;

  const DailyTask({
    required this.kind,
    required this.target,
    this.progress = 0,
    required this.reward,
    this.claimed = false,
  });

  bool get isCompleted => progress >= target;

  DailyTask copyWith({int? progress, bool? claimed}) {
    return DailyTask(
      kind: kind,
      target: target,
      progress: (progress ?? this.progress).clamp(0, target),
      reward: reward,
      claimed: claimed ?? this.claimed,
    );
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'target': target,
        'progress': progress,
        'reward': reward.name,
        'claimed': claimed,
      };

  factory DailyTask.fromJson(Map<String, dynamic> json) {
    final kind = DailyTaskKind.values.firstWhere(
      (e) => e.name == json['kind'],
      orElse: () => DailyTaskKind.feedAnyPet,
    );
    final reward = StickerType.values.firstWhere(
      (e) => e.name == json['reward'],
      orElse: () => StickerType.goldenBone,
    );
    return DailyTask(
      kind: kind,
      target: (json['target'] as num?)?.toInt() ?? 1,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      reward: reward,
      claimed: json['claimed'] as bool? ?? false,
    );
  }
}
