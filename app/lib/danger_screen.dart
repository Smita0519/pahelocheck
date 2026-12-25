import 'package:flutter/material.dart';
import 'photo_screen.dart';
import 'result_screen.dart';

// code (sent to the server) : label (shown to the parent)
const Map<String, String> signs = {
  'not_feeding': 'दूध राम्ररी चुस्दैन वा खान छाडेको छ',
  'fits': 'काम छुटेको छ (हातखुट्टा झट्का हान्ने वा अररो हुने)',
  'fast_breathing': 'छिटो-छिटो सास फेर्छ',
  'chest_pulling_in': 'सास फेर्दा कोखा वा छाती भित्र धस्सिन्छ',
  'hardly_moving': 'हातखुट्टा धेरै कम चलाउँछ वा चलाउँदैन',
  'very_sleepy': 'धेरै सुत्छ, उठाउन गाह्रो हुन्छ',
  'too_hot_or_cold': 'जिउ धेरै तातो वा धेरै चिसो छ',
  'yellow_palms_or_soles': 'हत्केला वा पैताला पहेँलो छ',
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => danger
                        ? const ResultScreen(answer: {
                'result': 'RED',
                'reasons': ['खतराका लक्षण'],
              })
            : PhotoScreen(
                ageHours: widget.ageHours, premature: widget.premature),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('खतराका लक्षण')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('के बच्चाले यी मध्ये कुनै लक्षणहरू देखाएको छ?',
              style: TextStyle(fontSize: 20)),
          for (final entry in signs.entries)
            CheckboxListTile(
              title: Text(entry.value),
              value: ticked.contains(entry.key),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (v) => setState(() {
                if (v == true) {
                  ticked.add(entry.key);
                  none = false;
                } else {
                  ticked.remove(entry.key);
                }
              }),
            ),
          CheckboxListTile(
            title: const Text('यीमध्ये कुनै पनि छैन'),
            value: none,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => setState(() {
              none = v ?? false;
              if (none) ticked.clear();
            }),
          ),
          FilledButton(
            onPressed: ticked.isNotEmpty || none ? next : null,
            child: const Text('अगाडि बढ्नुहोस्', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }
}