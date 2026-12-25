import 'package:flutter/material.dart';

const _results = {
  'GREEN': (Colors.green, 'पहेँलोपनको संकेत देखिएन। भोलि फेरि जाँच गर्नुहोस्।'),
  'YELLOW': (Colors.yellow, 'आजै स्वास्थ्य संस्था जानुहोस्।'),
  'RED': (Colors.red, 'अहिले नै अस्पताल जानुहोस्।'),
};

const _retakes = {
  'too_dark': 'फोटो अँध्यारो छ। झ्यालको उज्यालोमा फेरि खिच्नुहोस्।',
  'too_bright': 'फोटो धेरै उज्यालो छ। सिधा घामबाट टाढा गएर फेरि खिच्नुहोस्।',
  'blurry': 'फोटो स्पष्ट छैन। फोन स्थिर राखेर फेरि खिच्नुहोस्।',
  'not_on_skin': 'बाकसमा छाला देखिएन। बच्चाको खुला छालामा राखेर फेरि खिच्नुहोस्।',
};

const _reasons = {
  'danger_sign': 'A danger sign was ticked',
  'high_score': 'Strong signs of yellowing in the photo',
  'jaundice_score': 'Possible yellowing in the photo',
  'under_24_hours': 'Baby is under 24 hours old',
  'premature': 'Baby was born early',
};

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.answer});

  final Map<String, dynamic> answer;

  @override
  Widget build(BuildContext context) {
    final String? result = answer['result'];
    if (result == null) return retake(context);

    final (colour, message) = _results[result]!;
    final textColour = result == 'YELLOW' ? Colors.black : Colors.white;
    TextStyle style(double size) =>
        TextStyle(fontSize: size, color: textColour);

    return Scaffold(
      backgroundColor: colour,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Text(result, textAlign: TextAlign.center, style: style(48)),
            const SizedBox(height: 24),
            Text(message, textAlign: TextAlign.center, style: style(30)),
            const SizedBox(height: 24),
            for (final r in answer['reasons'] as List)
              Text(_reasons[r] ?? '',
                  textAlign: TextAlign.center, style: style(18)),
            const SizedBox(height: 32),
            Text('यो जाँच मात्र हो, रोगको निदान होइन।',
                textAlign: TextAlign.center, style: style(16)),
          ],
        ),
      ),
    );
  }

  Widget retake(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_retakes[answer['retake']] ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 24),
            FilledButton(
              // close this screen and the preview
              onPressed: () => Navigator.of(context)
                ..pop()
                ..pop(),
              child: const Text('Take again'),
            ),
          ],
        ),
      ),
    );
  }
}