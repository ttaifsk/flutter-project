import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/reading.dart';
import '../widgets/reading_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String filter = 'all';

  Future<List<Reading>> load() async {
    final rows = await SupabaseService.instance.fetchReadings(type: filter);
    return rows.map((e) => Reading.fromMap(e)).toList();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'sugar':
        return Icons.opacity; // قطرة (سكر)
      case 'pressure':
        return Icons.monitor_heart; // مراقبة/نبض (ضغط)
      case 'heart':
        return Icons.favorite; // قلب (نبض)
      default:
        return Icons.analytics; // عام
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'sugar':
        return const Color.fromARGB(255, 244, 187, 183);
      case 'pressure':
        return const Color.fromARGB(255, 231, 133, 166);
      case 'heart':
        return const Color.fromARGB(255, 98, 21, 142);
      default:
        return const Color.fromARGB(255, 72, 60, 94);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F3FF),
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: const Color.fromARGB(255, 206, 191, 233),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // فلتر بشكل Card
            Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(18),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    labelText: 'Filter',
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: filter,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'all', child: Text('All')),
                        DropdownMenuItem(value: 'sugar', child: Text('Blood Sugar')),
                        DropdownMenuItem(value: 'pressure', child: Text('Blood Pressure')),
                        DropdownMenuItem(value: 'heart', child: Text('Heart Rate')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => filter = v);
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: FutureBuilder<List<Reading>>(
                future: load(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final list = snapshot.data ?? [];
                  if (list.isEmpty) {
                    return const Center(child: Text('No readings yet.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final r = list[i];
                      final c = _colorForType(r.type);
                      final icon = _iconForType(r.type);

                      // كارد بظل + حواف + Ripple
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: Material(
                          elevation: 6,
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              // لو تبين لاحقاً تفتحين صفحة تفاصيل للقراءة
                              // Navigator.push(...)
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // دائرة أيقونة
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: c.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(icon, color: c, size: 26),
                                  ),
                                  const SizedBox(width: 12),

                                  // محتوى ReadingCard نفسه
                                  Expanded(
                                    child: ReadingCard(
                                      type: r.type,
                                      value1: r.value1,
                                      value2: r.value2,
                                      createdAt: r.createdAt,
                                      note: r.note,
                                      onDelete: () async {
                                        await SupabaseService.instance.deleteReading(r.id);
                                        if (!mounted) return;
                                        setState(() {});
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Deleted.')),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}