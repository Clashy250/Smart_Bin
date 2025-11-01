class RegisteredBin {
  final String id;
  final double latitude;
  final double longitude;
  final DateTime addedAt;

  RegisteredBin({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.addedAt,
  });

  factory RegisteredBin.fromJson(Map<String, dynamic> json) => RegisteredBin(
    id: json['id'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    addedAt: DateTime.parse(json['addedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'latitude': latitude,
    'longitude': longitude,
    'addedAt': addedAt.toIso8601String(),
  };
}
