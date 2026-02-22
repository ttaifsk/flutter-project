import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReadingCard extends StatelessWidget {
  final String type;
  final double value1;
  final double? value2;
  final DateTime createdAt;
  final String? note;
  final VoidCallback onDelete;

  const ReadingCard({
    super.key,
    required this.type,
    required this.value1,
    this.value2,
    required this.createdAt,
    this.note,
    required this.onDelete,
  });

  String get title {
    switch (type) {
      case 'sugar':
        return 'Blood Sugar';
      case 'pressure':
        return 'Blood Pressure';
      case 'heart':
        return 'Heart Rate';
      default:
        return type;
    }
  }

  String get valueText {
    if (type == 'pressure') {
      return '${value1.toStringAsFixed(0)}/${(value2 ?? 0).toStringAsFixed(0)}';
    }
    return value1.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final dt = DateFormat('yyyy-MM-dd  HH:mm').format(createdAt);

    return Card(
      child: ListTile(
        title: Text('$title • $valueText'),
        subtitle: Text(note == null || note!.isEmpty ? dt : '$dt\n$note'),
        isThreeLine: note != null && note!.isNotEmpty,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}