import 'package:flutter/material.dart';
import 'look.dart';
import 'photo_screen.dart';
import 'result_screen.dart';

// code (sent to the server) : label (shown to the parent)
const Map<String, String> signs = {
  'not_feeding': 'दूध चुस्दैन वा कम चुस्छ',
  'fits': 'जिउ झट्किन्छ वा अररो हुन्छ',
  'fast_breathing': 'छिटो सास फेर्छ',
  'chest_pulling_in': 'सास फेर्दा छाती भित्र धस्सिन्छ',
  'hardly_moving': 'हातखुट्टा कम चलाउँछ',
  'very_sleepy': 'उठाउन गाह्रो हुन्छ',
  'too_hot_or_cold': 'जिउ धेरै तातो वा चिसो छ',
  'yellow_palms_or_soles': 'हत्केला वा पैताला पहेँलो छ',
};

const _icons = {
  'not_feeding': Icons.local_drink,
  'fits': Icons.bolt,
  'fast_breathing': Icons.air,
  'chest_pulling_in': Icons.compress,
  'hardly_moving': Icons.accessibility_new,
  'very_sleepy': Icons.bedtime,
  'too_hot_or_cold': Icons.thermostat,
  'yellow_palms_or_soles': Icons.back_hand,
};

class DangerScreen extends StatefulWidget {
  const DangerScreen(
      {super.key, required this.ageHours, required this.premature});

  final int ageHours;
  final bool premature;

  @override
  State<DangerScreen> createState() => _DangerScreenState();
}

class _DangerScreenState extends State<DangerScreen> {
  final Set<String> ticked = {};
  bool none = false;

  void next() {
    final danger = ticked.isNotEmpty;
    final photoPage = PhotoScreen(
        ageHours: widget.ageHours, premature: widget.premature, danger: danger);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => danger
            // Red first, no waiting. The photo is extra.
            ? ResultScreen(answer: const {
                'result': 'RED',
                'reasons': ['danger_sign'],
              }, photoPage: photoPage)
            : photoPage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'खतराका लक्षण',
      step: 3,
      bottom: FilledButton(
        onPressed: ticked.isNotEmpty || none ? next : null,
        child: const Text('अगाडि बढ्नुहोस्'),
      ),
      children: [
        const Text('बच्चामा यीमध्ये कुनै लक्षण छ?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        for (final entry in signs.entries)
          TickCard(
            icon: _icons[entry.key]!,
            text: entry.value,
            ticked: ticked.contains(entry.key),
            colour: red,
            soft: softRed,
            onTap: () => setState(() {
              if (ticked.remove(entry.key)) return;
              ticked.add(entry.key);
              none = false;
            }),
          ),
        const SizedBox(height: 6),
        TickCard(
          icon: Icons.sentiment_satisfied_alt,
          text: 'यीमध्ये कुनै पनि छैन',
          ticked: none,
          onTap: () => setState(() {
            none = !none;
            if (none) ticked.clear();
          }),
        ),
      ],
    );
  }
}
