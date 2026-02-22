import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../widgets/app_text_field.dart';

class AddReadingScreen extends StatefulWidget {
  const AddReadingScreen({super.key});

  @override
  State<AddReadingScreen> createState() => _AddReadingScreenState();
}

class _AddReadingScreenState extends State<AddReadingScreen> {
  String type = 'sugar';
  final v1 = TextEditingController();
  final v2 = TextEditingController();
  final note = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    v1.dispose();
    v2.dispose();
    note.dispose();
    super.dispose();
  }

  bool get isPressure => type == 'pressure';

  IconData get _icon {
    switch (type) {
      case 'sugar':
        return Icons.opacity;
      case 'pressure':
        return Icons.monitor_heart;
      case 'heart':
        return Icons.favorite;
      default:
        return Icons.analytics;
    }
  }

  String get _unit {
    switch (type) {
      case 'sugar':
        return 'mg/dL';
      case 'pressure':
        return 'mmHg';
      case 'heart':
        return 'bpm';
      default:
        return '';
    }
  }

  String get _title {
    switch (type) {
      case 'sugar':
        return 'Blood Sugar';
      case 'pressure':
        return 'Blood Pressure';
      case 'heart':
        return 'Heart Rate';
      default:
        return 'Reading';
    }
  }

  List<Color> get _grad {
    switch (type) {
      case 'sugar':
        return const [Color(0xFFFFE1E7), Color(0xFFDCCBFF)];
      case 'pressure':
        return const [Color(0xFFFFD6E8), Color(0xFFC9E7FF)];
      case 'heart':
        return const [Color(0xFFFFD1D1), Color(0xFFD7C2FF)];
      default:
        return const [Color(0xFFEDE7FF), Color(0xFFDAD3FF)];
    }
  }

  Future<void> save() async {
    final n1 = double.tryParse(v1.text.trim());
    final n2 = double.tryParse(v2.text.trim());

    if (n1 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isPressure ? 'Enter systolic value' : 'Enter a valid number'),
        ),
      );
      return;
    }

    if (isPressure && n2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter diastolic value')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await SupabaseService.instance.addReading(
        type: type,
        value1: n1,
        value2: isPressure ? n2 : null,
        note: note.text.trim().isEmpty ? null : note.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved ✅')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _chip({
    required String value,
    required String label,
    required IconData icon,
  }) {
    final selected = type == value;
    return ChoiceChip(
      selected: selected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      onSelected: loading
          ? null
          : (_) {
              setState(() {
                type = value;
                // تنظيف الحقول عند تغيير النوع
                v1.clear();
                v2.clear();
              });
            },
      selectedColor: Colors.deepPurple.withOpacity(0.18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide(color: Colors.deepPurple.withOpacity(0.25)),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: selected ? Colors.deepPurple : Colors.black87,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F3FF),
      appBar: AppBar(
        title: const Text('Add Reading'),
        backgroundColor: const Color.fromARGB(255, 213, 196, 244),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header Gradient Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      colors: _grad,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 16,
                        offset: const Offset(0, 10),
                        color: Colors.black.withOpacity(0.08),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.65),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_icon, size: 28, color: Colors.deepPurple),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isPressure
                                  ? 'Enter systolic / diastolic values ($_unit)'
                                  : 'Enter your value ($_unit)',
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.65),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Main Card
                Material(
                  elevation: 10,
                  borderRadius: BorderRadius.circular(22),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Type',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),

                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _chip(value: 'sugar', label: 'Sugar', icon: Icons.opacity),
                            _chip(value: 'pressure', label: 'Pressure', icon: Icons.monitor_heart),
                            _chip(value: 'heart', label: 'Heart', icon: Icons.favorite),
                          ],
                        ),

                        const SizedBox(height: 16),

                        if (isPressure) ...[
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: v1,
                                  label: 'Systolic ($_unit)',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppTextField(
                                  controller: v2,
                                  label: 'Diastolic ($_unit)',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          AppTextField(
                            controller: v1,
                            label: 'Value ($_unit)',
                            keyboardType: TextInputType.number,
                          ),
                        ],

                        const SizedBox(height: 12),

                        AppTextField(
                          controller: note,
                          label: 'Note (optional)',
                        ),

                        const SizedBox(height: 18),

                        // Gradient Save Button
                        SizedBox(
                          height: 50,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [Color.fromARGB(255, 59, 38, 96), Color.fromARGB(255, 163, 145, 208)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 16,
                                  offset: const Offset(0, 10),
                                  color: Colors.deepPurple.withOpacity(0.25),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: loading ? null : save,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: loading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(Icons.check_circle_outline, color: Colors.white),
                                        SizedBox(width: 8),
                                        Text(
                                          'Save',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}