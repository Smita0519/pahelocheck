import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

const _results = {
  'GREEN': (Colors.green, 'फोटोमा बच्चाको छाला धेरै पहेँलो देखिएन। तर यो पक्का जाँच होइन। बच्चाको आँखा, हत्केला वा पैताला पहेँलो देखिए, वा बच्चाले दूध खान छाडे भने स्वास्थ्यकर्मीलाई देखाउनुहोस्। चिन्ता लागे स्वास्थ्य चौकीमा जानुहोस्।'),
  'YELLOW': (Colors.yellow, 'पहेँलोपनको सम्भावना देखियो। आजै नजिकको स्वास्थ्य चौकी वा स्वास्थ्यकर्मीलाई देखाउनुहोस्। बच्चालाई दूध खुवाउन नछाड्नुहोस्।'),
  'RED': (Colors.red, 'यो जोखिमपूर्ण हुन सक्छ। ढिलो नगरी बच्चालाई नजिकको अस्पताल लैजानुहोस्।'),
};

const _retakes = {
  'too_dark': 'फोटो अँध्यारो छ। झ्यालको उज्यालोमा फेरि खिच्नुहोस्।',
  'too_bright': 'फोटो धेरै उज्यालो छ। सिधा घामबाट टाढा गएर फेरि खिच्नुहोस्।',
  'blurry': 'फोटो स्पष्ट छैन। फोन स्थिर राखेर फेरि खिच्नुहोस्।',
  'not_on_skin': 'बाकसमा छाला देखिएन। बच्चाको खुला छालामा राखेर फेरि खिच्नुहोस्।',
};

const _reasons = {
  'danger_sign': 'खतराको लक्षण देखिएको छ',
  'high_score': 'फोटोमा पहेँलोपन धेरै देखियो',
  'jaundice_score': 'फोटोमा पहेँलोपन देखिन सक्छ',
  'under_24_hours': 'बच्चा जन्मेको २४ घण्टा पुगेको छैन',
  'premature': 'बच्चा समय नपुगी जन्मेको हो',
};

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.answer});

  final Map<String, dynamic> answer;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    play();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> play() async {
    final String? result = widget.answer['result'];
    final name = result?.toLowerCase() ?? 'retake';
    await player.stop();
    await player.play(AssetSource('audio/$name.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    final String? result = widget.answer['result'];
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
            Text(const {'GREEN': 'हरियो', 'YELLOW': 'पहेँलो', 'RED': 'रातो'}[result]!, textAlign: TextAlign.center, style: style(48)),
            const SizedBox(height: 24),
            Text(message, textAlign: TextAlign.center, style: style(30)),
            const SizedBox(height: 24),
                        for (final r in widget.answer['reasons'] as List)
              Text(_reasons[r] ?? '',
                  textAlign: TextAlign.center, style: style(18)),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: play,
              icon: const Icon(Icons.volume_up),
              label: const Text('फेरि सुन्नुहोस्'),
            ),
                        const SizedBox(height: 12),
            FilledButton.tonal(
              // back to Home, so age, ticks and photo are cleared
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('नयाँ जाँच सुरु गर्नुहोस्'),
            ),
            const SizedBox(height: 32),
            Text(
                'यो डेमो प्रोटोटाइप हो, वास्तविक बच्चाका लागि होइन। यसले जाँच गर्न सहयोग गर्छ, निदान गर्दैन।',
                textAlign: TextAlign.center,
                style: style(16)),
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
            Text(_retakes[widget.answer['retake']] ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 24),
            FilledButton(
              // close this screen and the preview
              onPressed: () => Navigator.of(context)
                ..pop()
                ..pop(),
              child: const Text('फेरि खिच्नुहोस्'),
            ),
          ],
        ),
      ),
    );
  }
}