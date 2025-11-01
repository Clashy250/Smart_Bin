class ThingSpeakFeed {
  final int entryId;
  final DateTime createdAt;
  final String? field1; // binId
  final String? field2; // level
  final String? field3; // collected
  final String? field4; // latitude
  final String? field5; // longitude

  ThingSpeakFeed({
    required this.entryId,
    required this.createdAt,
    this.field1,
    this.field2,
    this.field3,
    this.field4,
    this.field5,
  });

  /// A stable identifier for the bin. Prefer `field1` when set, otherwise
  /// fall back to a generated id using the entry id.
  String get binId => (field1 != null && field1!.trim().isNotEmpty) ? field1!.trim() : 'bin-$entryId';

  factory ThingSpeakFeed.fromJson(Map<String, dynamic> json) {
    return ThingSpeakFeed(
      entryId: json['entry_id'],
      createdAt: DateTime.parse(json['created_at']),
      field1: json['field1'],
      field2: json['field2'],
      field3: json['field3'],
      field4: json['field4'],
      field5: json['field5'],
    );
  }
}
