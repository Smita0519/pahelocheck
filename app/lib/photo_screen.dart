import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'delete_copy.dart' if (dart.library.js_interop) 'delete_copy_web.dart';
import 'look.dart';
import 'preview_screen.dart';

class PhotoScreen extends StatelessWidget {
  const PhotoScreen(
      {super.key,
      required this.ageHours,
      required this.premature,
      this.danger = false});

  final int ageHours;
  final bool premature;
  final bool danger; // a danger sign was ticked

  Future<void> pick(BuildContext context, ImageSource source) async {
    final photo = await ImagePicker().pickImage(source: source);
    if (photo == null) return; // user cancelled
    final bytes = await photo.readAsBytes();
    await deleteCopy(photo.path);
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewScreen(
            photo: bytes,
            ageHours: ageHours,
            premature: premature,
            danger: danger),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tips = [
      (Icons.wb_sunny, 'दिनको उज्यालोमा'),
      (Icons.flash_off, 'फ्ल्यास बन्द'),
      (Icons.lightbulb_outline, 'पहेँलो बत्ती बन्द'),
      (Icons.child_care, 'छाती वा निधारको खुला छाला'),
    ];
    return AppPage(
      title: 'फोटो खिच्ने तरिका',
      step: 4,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            style: bigButton(sun, darkTeal),
            onPressed: () => pick(context, ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text('फोटो खिच्नुहोस्'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => pick(context, ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('ग्यालरीबाट छान्नुहोस्'),
          ),
        ],
      ),
      children: [
        for (final (icon, tip) in tips)
          SoftCard(
            child: Row(
              children: [
                RoundIcon(icon, size: 56),
                const SizedBox(width: 16),
                Expanded(child: Text(tip)),
              ],
            ),
          ),
      ],
    );
  }
}
