import 'dart:convert';
import 'package:http/http.dart' as http;

// Change this to your laptop's IP. Keep http:// and :8000.
const String serverUrl = 'http://127.0.0.1:8000';

Future<Map<String, dynamic>> screen({
  required String photoPath,
  required int ageHours,
  required bool premature,
  required List<String> dangerSigns,
}) async {
  final request = http.MultipartRequest('POST', Uri.parse('$serverUrl/screen'))
    ..fields['age_hours'] = '$ageHours'
    ..fields['premature'] = '$premature'
    ..fields['danger_signs'] = dangerSigns.join(',')
    ..files.add(await http.MultipartFile.fromPath('photo', photoPath));

  final response = await request
      .send()
      .then(http.Response.fromStream)
      .timeout(const Duration(seconds: 30));

  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}: ${response.body}');
  }
  return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
}