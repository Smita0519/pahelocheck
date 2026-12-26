import 'dart:io';

// The camera leaves a copy of the photo in the app's own temporary folder. Remove it.
// A photo in the parent's gallery is never touched.
Future<void> deleteCopy(String path) async {
  if (!path.contains('/cache/') && !path.contains('/tmp/')) return;
  try {
    await File(path).delete();
  } catch (_) {} // already gone
}
