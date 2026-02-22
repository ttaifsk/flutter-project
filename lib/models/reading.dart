class Reading {
  final String id;
  final String userId;
  final String type; // sugar | pressure | heart
  final double value1;
  final double? value2;
  final String? note;
  final DateTime createdAt;

  Reading({
    required this.id,
    required this.userId,
    required this.type,
    required this.value1,
    this.value2,
    this.note,
    required this.createdAt,
  });

  factory Reading.fromMap(Map<String, dynamic> map) {
    return Reading(
      id: map['id'].toString(),
      userId: map['user_id'].toString(),
      type: map['type'].toString(),
      value1: (map['value1'] as num).toDouble(),
      value2: map['value2'] == null ? null : (map['value2'] as num).toDouble(),
      note: map['note']?.toString(),
      createdAt: DateTime.parse(map['created_at'].toString()),
    );
  }
}