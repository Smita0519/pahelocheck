import 'package:flutter/material.dart';
import 'danger_screen.dart';

// 25 -> २५
String nepali(int n) =>
    n.toString().split('').map((c) => '०१२३४५६७८९'[int.parse(c)]).join();

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  int? days;
  int? hours;
  bool? premature;
  String? error;

  void next() {
    String? problem;
    if (days == null || hours == null) {
      problem = 'दिन र घण्टा दुवै छान्नुहोस् (० पनि छान्न मिल्छ)।';
    } else if (days! * 24 + hours! > 672) {
      problem = 'यो जाँच २८ दिनसम्मका बच्चाका लागि मात्र हो।';
    } else if (premature == null) {
      problem = 'बच्चा ३७ हप्ता नपुगी जन्मेको हो वा होइन, छान्नुहोस्।';
    }
    setState(() => error = problem);
    if (problem != null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DangerScreen(
            ageHours: days! * 24 + hours!, premature: premature!),
      ),
    );
  }

  // a list from 0 to max, shown in Nepali digits
  Widget numberList(String label, int max, void Function(int?) onChanged) {
    return DropdownButtonFormField<int>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      menuMaxHeight: 300,
      items: [
        for (var i = 0; i <= max; i++)
          DropdownMenuItem(value: i, child: Text(nepali(i))),
      ],
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('बच्चाको बारेमा')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('बच्चा जन्मेको कति समय भयो? (जस्तै: ३ दिन र २ घण्टा)',
              style: TextStyle(fontSize: 20)),
          const SizedBox(height: 12),
          numberList('दिन', 28, (v) => days = v),
          const SizedBox(height: 12),
          numberList('घण्टा', 23, (v) => hours = v),
          const SizedBox(height: 24),
          const Text(
              'के बच्चा ३७ हप्ता (करिब साढे आठ महिना) नपुगी जन्मेको हो?',
              style: TextStyle(fontSize: 20)),
          const Text('थाहा नभए "हो" छान्नुहोस्।'),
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
            child: const Text('अर्को', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }
}