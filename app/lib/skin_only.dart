import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';

// Cuts out the skin inside the yellow box, on the phone, so the face and the room are never sent.
// The new picture also has no place, date or phone name hidden in it, as camera photos can have.
// The server looks at the middle half of a photo, so we put the skin there
// and fill the sides with mirror copies of the same skin.
Future<Uint8List> skinOnly(Uint8List photo) async {
  final image = await decodeImageFromList(photo);
  final side = min(image.width, image.height) / 2;
  final box = Rect.fromCenter(
      center: Offset(image.width / 2, image.height / 2),
      width: side,
      height: side);
  final size = min(side, 300) ~/ 2 * 2.0; // small and even

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final paint = Paint()
    ..filterQuality = FilterQuality.medium
    ..isAntiAlias = false;
  for (final x in [-1, 0, 1]) {
    for (final y in [-1, 0, 1]) {
      canvas.save();
      canvas.translate(size / 2 + (x == 0 ? 0 : x * size + size),
          size / 2 + (y == 0 ? 0 : y * size + size));
      canvas.scale(x == 0 ? 1 : -1, y == 0 ? 1 : -1);
      canvas.drawImageRect(image, box, Rect.fromLTWH(0, 0, size, size), paint);
      canvas.restore();
    }
  }
  final small =
      await recorder.endRecording().toImage(size.toInt() * 2, size.toInt() * 2);
  final data = await small.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  small.dispose();
  return data!.buffer.asUint8List();
}
