import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'hospital_screen.dart';
import 'look.dart';

const _results = {
  'GREEN': (Color(0xFF8FD29B), 'छाला धेरै पहेँलो देखिएन। तर यो पक्का जाँच होइन। आँखा, हत्केला वा पैताला पहेँलो भए वा दूध नचुसे स्वास्थ्यकर्मीलाई देखाउनुहोस्।'),
  'YELLOW': (sun, 'पहेँलोपन हुन सक्छ। आजै स्वास्थ्यकर्मीलाई देखाउनुहोस्। दूध खुवाइरहनुहोस्।'),
  'RED': (red, 'जोखिम हुन सक्छ। अहिले नै अस्पताल लैजानुहोस्।'),
};

const _retakes = {
  'too_dark': 'फोटो अँध्यारो भयो। उज्यालोमा खिच्नुहोस्।',
  'too_bright': 'फोटो धेरै उज्यालो भयो। घामबाट टाढा खिच्नुहोस्।',
  'blurry': 'फोटो धमिलो भयो। फोन स्थिर राख्नुहोस्।',
  'not_on_skin': 'छाला देखिएन। बाकसमा खुला छाला राख्नुहोस्।',
};

const _reasons = {
  'danger_sign': 'खतराको लक्षण छ',
  'high_score': 'धेरै पहेँलोपन देखियो',
  'jaundice_score': 'फोटोमा पहेँलोपन देखियो',
  'under_24_hours': 'जन्मेको २४ घण्टा पुगेको छैन',
  'premature': 'समय नपुगी जन्मेको',
  'photo_checked': 'फोटो जाँचियो, नतिजा रातो नै रहन्छ',
  'photo_unclear': 'फोटो राम्रो आएन, तर नपर्खनुहोस्',
};

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.answer, this.photoPage});

  final Map<String, dynamic> answer;
  final Widget? photoPage; // set when Red came from a danger sign, before a photo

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
    final (name, icon) = const {
      'GREEN': ('हरियो', Icons.visibility),
      'YELLOW': ('पहेँलो', Icons.medical_services),
      'RED': ('रातो', Icons.local_hospital),
    }[result]!;

    return Scaffold(
      backgroundColor: colour,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            Center(
              child: RoundIcon(icon,
                  size: 120,
                  back: Colors.white,
                  front: result == 'RED' ? darkRed : darkTeal),
            ),
            const SizedBox(height: 12),
            Text(name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 44, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(message,
                      style: TextStyle(
                          fontSize: result == 'GREEN' ? 22 : 25,
                          height: 1.5,
                          fontWeight: FontWeight.w600)),
                  for (final r in widget.answer['reasons'] as List)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline),
                          const SizedBox(width: 8),
                          Expanded(child: Text(_reasons[r] ?? '')),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  if (result == 'RED') ...[
                    FilledButton.icon(
                      style: bigButton(darkRed, Colors.white),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const HospitalScreen()),
                      ),
                      icon: const Icon(Icons.local_hospital),
                      label: const Text('नजिकको अस्पताल',
                          textAlign: TextAlign.center),
                    ),
                    const SizedBox(height: 12),
                  ],
                  FilledButton.icon(
                    onPressed: play,
                    icon: const Icon(Icons.volume_up),
                    label: const Text('फेरि सुन्नुहोस्'),
                  ),
                  if (widget.photoPage != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        player.stop();
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => widget.photoPage!));
                      },
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('फोटो पनि खिच्नुहोस्'),
                    ),
                  ],
                ],
              ),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: darkTeal, width: 2),
              ),
              // back to Home, so age, ticks and photo are cleared
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('नयाँ जाँच सुरु गर्नुहोस्'),
            ),
            const SizedBox(height: 20),
            Text(
                'डेमो मात्र, वास्तविक बच्चाका लागि होइन। यो निदान होइन।',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Widget retake(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const RoundIcon(Icons.no_photography, size: 120, back: sun),
                const SizedBox(height: 24),
                SoftCard(
                  child: Text(_retakes[widget.answer['retake']] ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 24,
                          height: 1.5,
                          fontWeight: FontWeight.w600)),
                ),
                FilledButton.icon(
                  // close this screen and the preview
                  onPressed: () => Navigator.of(context)
                    ..pop()
                    ..pop(),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('फेरि खिच्नुहोस्'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
