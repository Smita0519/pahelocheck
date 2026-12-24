// Change to false on Day 2, when the real server is ready
const bool useFake = true;

int _next = 0;

const List<Map<String, dynamic>> _samples = [
  {'result': 'GREEN', 'score': 0.12, 'reasons': [], 'retake': null},
  {'result': 'YELLOW', 'score': 0.62, 'reasons': ['jaundice_score'], 'retake': null},
  {'result': 'RED', 'score': 0.91, 'reasons': ['high_score'], 'retake': null},
  {'result': null, 'score': null, 'reasons': [], 'retake': 'too_dark'},
];

Future<Map<String, dynamic>> screen({
  String? photoPath,
  required int ageHours,
  required bool premature,
  required List<String> dangerSigns,
}) async {
  if (useFake) {
    await Future.delayed(const Duration(seconds: 1));
    return _samples[_next++ % _samples.length]; // one after another
  }
  throw UnimplementedError('The real request comes on Day 2');
}