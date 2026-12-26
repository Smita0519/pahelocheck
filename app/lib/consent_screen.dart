import 'package:flutter/material.dart';
import 'look.dart';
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
    return AppPage(
      title: 'सहमति',
      step: 1,
      bottom: FilledButton(
        // null keeps the button disabled
        onPressed: agreed
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuestionsScreen()),
                )
            : null,
        child: const Text('अगाडि बढ्नुहोस्'),
      ),
      children: [
        const SizedBox(height: 12),
        const Center(
          child: RoundIcon(Icons.verified_user,
              size: 120, back: teal),
        ),
        const SizedBox(height: 28),
        for (final (icon, text) in const [
          (Icons.crop, 'छालाको सानो भाग र तपाईंका जवाफ मात्र पठाइन्छ'),
          (Icons.phone_android, 'पूरा फोटो फोनबाट बाहिर जाँदैन'),
          (Icons.lock, 'हामी फोटो जम्मा गर्दैनौं'),
        ])
          SoftCard(
            child: Row(
              children: [
                RoundIcon(icon, size: 48),
                const SizedBox(width: 16),
                Expanded(child: Text(text)),
              ],
            ),
          ),
        TickCard(
          icon: Icons.thumb_up,
          text: 'म सहमत छु',
          ticked: agreed,
          onTap: () => setState(() => agreed = !agreed),
        ),
      ],
    );
  }
}
