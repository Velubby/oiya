class Place {
  const Place({required this.id, required this.name, required this.lat, required this.lng, this.radiusM = 200});

  final String id;
  final String name;
  final double lat;
  final double lng;
  final double radiusM;

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'lat': lat, 'lng': lng, 'radiusM': radiusM};

  factory Place.fromMap(Map<dynamic, dynamic> map) => Place(
    id: map['id'] as String,
    name: map['name'] as String,
    lat: (map['lat'] as num).toDouble(),
    lng: (map['lng'] as num).toDouble(),
    radiusM: (map['radiusM'] as num?)?.toDouble() ?? 200,
  );
}
