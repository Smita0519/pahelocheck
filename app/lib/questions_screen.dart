import 'package:flutter/material.dart';
import 'danger_screen.dart';
import 'look.dart';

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
      problem = 'दिन र घण्टा दुवै छान्नुहोस्।';
    } else if (days! * 24 + hours! > 672) {
      problem = 'यो २८ दिनसम्मका बच्चाका लागि हो।';
    } else if (premature == null) {
      problem = '"हो" वा "होइन" छान्नुहोस्।';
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
        filled: true,
        fillColor: softTeal,
        border: UnderlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      menuMaxHeight: 300,
      items: [
        for (var i = 0; i <= max; i++)
          DropdownMenuItem(value: i, child: Text(nepali(i))),
      ],
      onChanged: (v) => setState(() {
        onChanged(v);
        error = null;
      }),
    );
  }

  Widget choice(String text, bool value) {
    final chosen = premature == value;
    return Expanded(
      child: Semantics(
        selected: chosen,
        child: FilledButton(
          style: bigButton(chosen ? teal : softTeal, darkTeal),
          onPressed: () => setState(() {
            premature = value;
            error = null;
          }),
          child: Text(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const question = TextStyle(fontSize: 19, fontWeight: FontWeight.w600);
    return AppPage(
      title: 'बच्चाको बारेमा',
      step: 2,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: softRed, borderRadius: BorderRadius.circular(16)),
              child: Text(error!, style: const TextStyle(color: darkRed)),
            ),
          FilledButton(onPressed: next, child: const Text('अर्को')),
        ],
      ),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RoundIcon(Icons.cake),
              const SizedBox(height: 12),
              const Text('बच्चा जन्मेको कति भयो?',
                  style: question),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: numberList('दिन', 28, (v) => days = v)),
                  const SizedBox(width: 12),
                  Expanded(child: numberList('घण्टा', 23, (v) => hours = v)),
                ],
              ),
            ],
          ),
        ),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RoundIcon(Icons.calendar_month),
              const SizedBox(height: 12),
              const Text(
                  '३७ हप्ता (साढे ८ महिना) नपुगी जन्मेको हो?',
                  style: question),
              const SizedBox(height: 4),
              const Text('थाहा नभए "हो" छान्नुहोस्।',
                  style: TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              Row(
                children: [
                  choice('हो', true),
                  const SizedBox(width: 12),
                  choice('होइन', false),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
