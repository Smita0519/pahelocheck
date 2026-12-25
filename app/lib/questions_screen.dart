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
      problem = 'दिन र घण्टा दुवै लेख्नुहोस् (0 पनि लेख्न मिल्छ)।';
    } else if (h > 23) {
      problem = 'घण्टा 0 देखि २३ सम्म हुनुपर्छ।';
    } else if (d * 24 + h > 672) {
      problem = 'यो जाँच २८ दिनसम्मका बच्चाका लागि मात्र हो।';
    } else if (premature == null) {
      problem = 'बच्चा ३७ हप्ता नपुगी जन्मेको हो वा होइन, छान्नुहोस्।';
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
      appBar: AppBar(title: const Text('बच्चाको बारेमा')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('बच्चा जन्मेको कति समय भयो? (जस्तै: ३ दिन र २ घण्टा)', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 12),
          numberBox('दिन', days),
          const SizedBox(height: 12),
          numberBox('घण्टा', hours),
          const SizedBox(height: 24),
          const Text('के बच्चा ३७ हप्ता नपुगी जन्मेको हो?', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            emptySelectionAllowed: true,
            segments: const [
              ButtonSegment(value: true, label: Text('हो')),
              ButtonSegment(value: false, label: Text('होइन')),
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
            child: const Text('अगाडि बढ्नुहोस्', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }
}