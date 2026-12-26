import 'package:flutter/material.dart';
import 'consent_screen.dart';
import 'look.dart';
import 'server.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void editServer(BuildContext context) {
    var text = serverUrl;
    showDialog(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Server address'),
        content: TextFormField(
          initialValue: text,
          keyboardType: TextInputType.url,
          onChanged: (value) => text = value,
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await saveServerUrl(text);
              if (dialog.mounted) Navigator.pop(dialog);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: teal,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  child: Column(
                    children: [
                      const BabyFace(),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onLongPress: () => editServer(context),
                        child: const Text('PahenloCheck',
                            style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: darkTeal)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              decoration: const BoxDecoration(
                color: softTeal,
                borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const Text(
                      'एउटा फोटोबाट बच्चाको पहेँलोपन जाँच्नुहोस्',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: darkTeal),
                    ),
                    const SizedBox(height: 24),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RoundIcon(Icons.camera_alt, size: 56),
                        Icon(Icons.chevron_right, color: darkTeal, size: 32),
                        RoundIcon(Icons.health_and_safety, size: 56),
                        Icon(Icons.chevron_right, color: darkTeal, size: 32),
                        RoundIcon(Icons.volume_up, size: 56),
                      ],
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      style: bigButton(sun, darkTeal),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ConsentScreen()),
                      ),
                      child: const Text('सुरु गर्नुहोस्'),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'यो जाँच हो, रोगको निदान होइन।',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: darkTeal),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
