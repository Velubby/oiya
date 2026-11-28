import 'trigger.dart';

class Oiya {
  const Oiya({
    required this.id,
    required this.createdAt,
    this.note,
    this.level,
    this.photoPath,
    this.lat,
    this.lng,
    this.accuracyM,
    this.expiresAt,
    this.doneAt,
    this.triggers = const [],
  });

  final String id;
  final String? note;
  final String? level;
  final String? photoPath;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final DateTime? doneAt;
  final List<Trigger> triggers;

  bool get isDone => doneAt != null;

  bool get isExpired => isExpiredAt(DateTime.now());

  bool get isActive => isActiveAt(DateTime.now());

  bool isExpiredAt(DateTime now) => expiresAt != null && !expiresAt!.isAfter(now);

  bool isActiveAt(DateTime now) => !isDone && !isExpiredAt(now);

  bool get hasLocation => lat != null && lng != null;

  TimeTrigger? get timeTrigger => triggers.whereType<TimeTrigger>().firstOrNull;

  NearTrigger? get nearTrigger => triggers.whereType<NearTrigger>().firstOrNull;

  String get title {
    final text = note?.trim();
    if (text != null && text.isNotEmpty) return text;
    final zone = level?.trim();
    if (zone != null && zone.isNotEmpty) return 'Parked · $zone';
    if (expiresAt != null) return 'Parked here';
    final near = nearTrigger;
    if (near != null) return near.label == null ? 'Near here' : 'Near ${near.label}';
    if (photoPath != null) return 'Photo';
    return 'oiya';
  }

  Oiya done() => _copy(doneAt: DateTime.now());

  Oiya undone() => _copy(clearDone: true);

  Oiya extended() => _copy(expiresAt: DateTime.now().add(const Duration(hours: 24)));

  Oiya _copy({DateTime? doneAt, bool clearDone = false, DateTime? expiresAt}) {
    return Oiya(
      id: id,
      note: note,
      level: level,
      photoPath: photoPath,
      lat: lat,
      lng: lng,
      accuracyM: accuracyM,
      createdAt: createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      doneAt: clearDone ? null : (doneAt ?? this.doneAt),
      triggers: triggers,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'note': note,
    'level': level,
    'photoPath': photoPath,
    'lat': lat,
    'lng': lng,
    'accuracyM': accuracyM,
    'createdAt': createdAt.toIso8601String(),
    'expiresAt': expiresAt?.toIso8601String(),
    'doneAt': doneAt?.toIso8601String(),
    'triggers': triggers.map((trigger) => trigger.toMap()).toList(),
  };

  factory Oiya.fromMap(Map<dynamic, dynamic> map) {
    final rawTriggers = (map['triggers'] as List<dynamic>?) ?? const [];
    return Oiya(
      id: map['id'] as String,
      note: map['note'] as String?,
      level: map['level'] as String?,
      photoPath: map['photoPath'] as String?,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      accuracyM: (map['accuracyM'] as num?)?.toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      expiresAt: _date(map['expiresAt']),
      doneAt: _date(map['doneAt']),
      triggers: rawTriggers.map((trigger) => Trigger.fromMap(trigger as Map<dynamic, dynamic>)).toList(),
    );
  }

  static DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;
}
