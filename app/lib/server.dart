import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String defaultUrl = 'https://pahelocheck.onrender.com';
String serverUrl = defaultUrl;

Future<void> loadServerUrl() async {
  final prefs = await SharedPreferences.getInstance();
  serverUrl = prefs.getString('serverUrl') ?? defaultUrl;
}

// an empty box goes back to the normal server
Future<void> saveServerUrl(String text) async {
  var url = text.trim();
  if (url.endsWith('/')) url = url.substring(0, url.length - 1);
  serverUrl = url.isEmpty ? defaultUrl : url;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('serverUrl', serverUrl);
}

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
      .timeout(const Duration(seconds: 90));

  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}: ${response.body}');
  }
  return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
}