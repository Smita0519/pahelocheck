import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'preview_screen.dart';

class PhotoScreen extends StatelessWidget {
  const PhotoScreen(
      {super.key, required this.ageHours, required this.premature});

  final int ageHours;
  final bool premature;

  Future<void> pick(BuildContext context, ImageSource source) async {
    final photo = await ImagePicker().pickImage(source: source);
    if (photo == null || !context.mounted) return; // user cancelled
    Navigator.push(
      context,
      MaterialPageRoute(
                builder: (_) => PreviewScreen(
            photoPath: photo.path, ageHours: ageHours, premature: premature),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tips = [
      'Use daylight near a window.',
      'Do not use flash.',
      'Turn off yellow bulbs.',
      'Photograph bare skin of the chest or forehead.',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Photo tips')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          for (final tip in tips)
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: Text(tip, style: const TextStyle(fontSize: 18)),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => pick(context, ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take photo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => pick(context, ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose from gallery'),
          ),
        ],
      ),
    );
  }
}