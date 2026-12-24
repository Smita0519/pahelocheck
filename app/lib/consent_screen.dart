import 'package:flutter/material.dart';
import 'questions_screen.dart';

class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool agreed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consent')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'The photo of your baby is sent to a server for checking. '
              'Our code does not store it.',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 24),
            CheckboxListTile(
              title: const Text('I agree'),
              value: agreed,
              onChanged: (value) => setState(() => agreed = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 24),
            FilledButton(
              // null keeps the button disabled
              onPressed: agreed
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                                                   builder: (_) => const QuestionsScreen(),
                        ),
                      )
                  : null,
              child: const Text('Continue', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}