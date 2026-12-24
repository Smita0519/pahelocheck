import 'package:flutter/material.dart';
import 'photo_screen.dart';
import 'result_screen.dart';

// code (sent to the server) : label (shown to the parent)
const Map<String, String> signs = {
  'not_feeding': 'Not feeding well',
  'fits': 'Fits (convulsions)',
  'fast_breathing': 'Fast breathing',
  'chest_pulling_in': 'Chest pulling in',
  'hardly_moving': 'Hardly moving',
  'very_sleepy': 'Very sleepy',
  'too_hot_or_cold': 'Too hot or too cold',
  'yellow_palms_or_soles': 'Yellow palms or soles',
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
                'reasons': ['danger_sign'],
              })
            : PhotoScreen(
                ageHours: widget.ageHours, premature: widget.premature),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danger signs')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Does the baby have any of these?',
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
            title: const Text('None of these'),
            value: none,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => setState(() {
              none = v ?? false;
              if (none) ticked.clear();
            }),
          ),
          FilledButton(
            onPressed: ticked.isNotEmpty || none ? next : null,
            child: const Text('Next', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }
}