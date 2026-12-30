import '../config/app_config.dart';

enum PetType { bello, luna, hoppel, fipsi, pippa, milo }

enum PetActivity { idle, eating, bathing, sleeping }

extension PetTypeInfo on PetType {
  bool get isStarter =>
      this == PetType.bello ||
      this == PetType.luna ||
      this == PetType.hoppel;

  static const List<PetType> starterPets = [
    PetType.bello,
    PetType.luna,
    PetType.hoppel,
  ];

  static const List<PetType> unlockablePets = [
    PetType.fipsi,
    PetType.pippa,
    PetType.milo,
  ];
}

class PetState {
  final PetType type;
  final int hunger; // 0..maxPetStat (higher = fuller)
  final int clean; // 0..maxPetStat (higher = cleaner)
  final int rest; // 0..maxPetStat (higher = more rested)
  final bool isSleeping;

  const PetState({
    required this.type,
    this.hunger = 3,
    this.clean = 3,
    this.rest = 4,
    this.isSleeping = false,
  });

  PetState copyWith({
    int? hunger,
    int? clean,
    int? rest,
    bool? isSleeping,
  }) {
    return PetState(
      type: type,
      hunger: (hunger ?? this.hunger).clamp(0, AppConfig.maxPetStat),
      clean: (clean ?? this.clean).clamp(0, AppConfig.maxPetStat),
      rest: (rest ?? this.rest).clamp(0, AppConfig.maxPetStat),
      isSleeping: isSleeping ?? this.isSleeping,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'hunger': hunger,
        'clean': clean,
        'rest': rest,
        'isSleeping': isSleeping,
      };

  factory PetState.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'bello';
    final type = PetType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => PetType.bello,
    );
    return PetState(
      type: type,
      hunger: (json['hunger'] as num?)?.toInt() ?? 3,
      clean: (json['clean'] as num?)?.toInt() ?? 3,
      rest: (json['rest'] as num?)?.toInt() ?? 4,
      isSleeping: json['isSleeping'] as bool? ?? false,
    );
  }
}
