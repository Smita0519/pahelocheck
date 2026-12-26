import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'look.dart';
import 'result_screen.dart';
import 'server.dart';
import 'skin_only.dart';

// With a danger sign the result is always Red, whatever the photo shows.
Map<String, dynamic> keepRed(Map<String, dynamic> answer) => {
      'result': 'RED',
      'reasons': [
        'danger_sign',
        if (answer['retake'] != null)
          'photo_unclear'
        else if ((answer['reasons'] as List).isEmpty)
          'photo_checked'
        else
          ...answer['reasons'] as List,
      ],
    };

class PreviewScreen extends StatefulWidget {
  const PreviewScreen(
      {super.key,
      required this.photo,
      required this.ageHours,
      required this.premature,
      this.danger = false});

  final Uint8List photo;
  final int ageHours;
  final bool premature;
  final bool danger;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  // width divided by height of the photo, needed to place the box
  late final Future<double> ratio = readRatio();
  bool busy = false;

  Future<double> readRatio() async {
    final image = await decodeImageFromList(widget.photo);
    return image.width / image.height;
  }

  Future<void> use() async {
    if (busy || !mounted) return; // ignore double taps and closed screens
    setState(() => busy = true);
    try {
      final answer = await screen(
        photo: await skinOnly(widget.photo),
        ageHours: widget.ageHours,
        premature: widget.premature,
        dangerSigns: [],
      );
      if (!mounted) return;
      Navigator.push(context,
          MaterialPageRoute(
              builder: (_) => ResultScreen(
                  answer: widget.danger ? keepRed(answer) : answer)));
    } catch (e) {
      debugPrint('$e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 30),
        content: const Text('इन्टरनेट जोडिएन। '
            'चिन्ता भए स्वास्थ्य संस्था जानुहोस्।'),
        action: SnackBarAction(label: 'फेरि प्रयास', onPressed: use),
      ));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: darkTeal,
        title: const Text('फोटो जाँच्नुहोस्'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: FutureBuilder<double>(
                  future: ratio,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }
                    return Center(
                      child: AspectRatio(
                        aspectRatio: snapshot.data!,
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final side = min(c.maxWidth, c.maxHeight) / 2;
                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.memory(widget.photo),
                                ),
                                Center(
                                  child: Container(
                                    width: side,
                                    height: side,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: sun, width: 5),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text('बाकसमा छाला मात्र छ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
              const Text('यति भाग मात्र पठाइन्छ',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('फेरि खिच्नुहोस्'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: bigButton(sun, darkTeal).copyWith(
                        textStyle: const WidgetStatePropertyAll(TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 18, fontWeight: FontWeight.w600)),
                      ),
                      onPressed: busy ? null : use,
                      child: Text(busy ? 'कृपया पर्खनुहोस्...' : 'ठिक छ'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
