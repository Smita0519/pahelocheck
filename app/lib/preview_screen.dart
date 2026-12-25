import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'result_screen.dart';
import 'server.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen(
      {super.key,
      required this.photoPath,
      required this.ageHours,
      required this.premature});

  final String photoPath;
  final int ageHours;
  final bool premature;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  // width divided by height of the photo, needed to place the box
  late final Future<double> ratio = readRatio();
  bool busy = false;

  Future<double> readRatio() async {
    final bytes = await File(widget.photoPath).readAsBytes();
    final image = await decodeImageFromList(bytes);
    return image.width / image.height;
  }

  Future<void> use() async {
    if (busy || !mounted) return; // ignore double taps and closed screens
    setState(() => busy = true);
    try {
      final answer = await screen(
        photoPath: widget.photoPath,
        ageHours: widget.ageHours,
        premature: widget.premature,
        dangerSigns: [],
      );
      if (!mounted) return;
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => ResultScreen(answer: answer)));
    } catch (e) {
      debugPrint('$e');
      if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 30),
        content: const Text('इन्टरनेट छैन वा सर्भरसँग जोडिन सकिएन। '
            'शिशुको चिन्ता छ भने स्वास्थ्य संस्था जानुहोस्।'),
        action: SnackBarAction(label: 'फेरि प्रयास', onPressed: use),
      ));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('फोटो जाँच्नुहोस्')),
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
                      return const Center(child: CircularProgressIndicator());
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
                                Image.file(File(widget.photoPath)),
                                Center(
                                  child: Container(
                                    width: side,
                                    height: side,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Colors.white, width: 4),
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
              const Text('के बाकसभित्र छाला मात्र देखिन्छ?',
                  style: TextStyle(fontSize: 20)),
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
                      onPressed: busy ? null : use,
                      child: Text(busy ? 'कृपया पर्खनुहोस्...': 'ठिक छ'),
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