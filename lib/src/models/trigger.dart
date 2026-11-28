sealed class Trigger {
  const Trigger();

  Map<String, dynamic> toMap();

  static Trigger fromMap(Map<dynamic, dynamic> map) {
    switch (map['type']) {
      case 'time':
        return TimeTrigger(DateTime.parse(map['at'] as String));
      case 'near':
        return NearTrigger(
          lat: (map['lat'] as num).toDouble(),
          lng: (map['lng'] as num).toDouble(),
          radiusM: (map['radiusM'] as num?)?.toDouble() ?? 200,
          label: map['label'] as String?,
        );
    }
    throw FormatException('Unknown trigger: ${map['type']}');
  }
}

class TimeTrigger extends Trigger {
  const TimeTrigger(this.at);

  final DateTime at;

  @override
  Map<String, dynamic> toMap() => {'type': 'time', 'at': at.toIso8601String()};
}

class NearTrigger extends Trigger {
  const NearTrigger({required this.lat, required this.lng, this.radiusM = 200, this.label});

  final double lat;
  final double lng;
  final double radiusM;
  final String? label;

  @override
  Map<String, dynamic> toMap() => {'type': 'near', 'lat': lat, 'lng': lng, 'radiusM': radiusM, 'label': label};
}
