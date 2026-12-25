import 'package:flutter/material.dart';
import 'consent_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PahenloCheck')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'बच्चाको छालाको फोटोबाट पहेँलोपन जाँच गर्नुहोस्।',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                                    builder: (_) => const ConsentScreen(),
                ),
              ),
              child: const Text('सुरु गर्नुहोस्', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 32),
            const Text(
              'यो जाँच मात्र हो, रोगको निदान होइन।',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}