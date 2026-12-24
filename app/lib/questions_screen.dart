import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'danger_screen.dart';

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  final days = TextEditingController();
  final hours = TextEditingController();
  bool? premature;
  String? error;

  void next() {
    final d = int.tryParse(days.text);
    final h = int.tryParse(hours.text);

    String? problem;
    if (d == null || h == null) {
      problem = 'Enter both days and hours (0 is allowed).';
    } else if (h > 23) {
      problem = 'Hours must be 0 to 23.';
    } else if (d * 24 + h > 672) {
      problem = 'This check is only for babies up to 28 days old.';
    } else if (premature == null) {
      problem = 'Choose whether the baby was born early.';
    }
    setState(() => error = problem);
    if (problem != null) return;

    final ageHours = d! * 24 + h!;
    Navigator.push(
      context,
      MaterialPageRoute(
                builder: (_) =>
            DangerScreen(ageHours: ageHours, premature: premature!),
      ),
    );
  }

  Widget numberBox(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(2),
      ],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About your baby')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('How old is the baby?', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 12),
          numberBox('Days', days),
          const SizedBox(height: 12),
          numberBox('Hours', hours),
          const SizedBox(height: 24),
          const Text('Was the baby born early?', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            emptySelectionAllowed: true,
            segments: const [
              ButtonSegment(value: true, label: Text('Yes')),
              ButtonSegment(value: false, label: Text('No')),
            ],
            selected: {?premature},
            onSelectionChanged: (s) => setState(() => premature = s.firstOrNull),
          ),
          const SizedBox(height: 24),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: next,
            child: const Text('Next', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }
}