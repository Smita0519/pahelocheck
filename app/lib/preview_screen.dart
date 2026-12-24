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

  Future<double> readRatio() async {
    final bytes = await File(widget.photoPath).readAsBytes();
    final image = await decodeImageFromList(bytes);
    return image.width / image.height;
  }

    bool busy = false;

  Future<void> use() async {
    if (busy) return; // ignore double taps
    busy = true;
    final answer = await screen(
      photoPath: widget.photoPath,
      ageHours: widget.ageHours,
      premature: widget.premature,
      dangerSigns: [],
    );
    busy = false;
    if (!mounted) return;
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => ResultScreen(answer: answer)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview')),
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
              const Text('Is the box full of skin?',
                  style: TextStyle(fontSize: 20)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Take again'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child:
                        FilledButton(onPressed: use, child: const Text('Use')),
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