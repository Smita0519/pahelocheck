import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'hospitals.dart';
import 'look.dart';
import 'questions_screen.dart' show nepali;

// The 3 nearest hospitals with their own phone numbers.
// The location is used only on this phone. It is never sent to our server.
class HospitalScreen extends StatefulWidget {
  const HospitalScreen({super.key});

  @override
  State<HospitalScreen> createState() => _HospitalScreenState();
}

class _HospitalScreenState extends State<HospitalScreen> {
  bool looking = true;
  bool fromPhone = false; // false when the parent picked a district
  double? lat, lon;

  @override
  void initState() {
    super.initState();
    findMe();
  }

  Future<void> findMe() async {
    Position? here;
    try {
      var allowed = await Geolocator.checkPermission();
      if (allowed == LocationPermission.denied) {
        allowed = await Geolocator.requestPermission();
      }
      here = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 12)),
      );
    } catch (e) {
      debugPrint('$e'); // off, refused or too slow: the parent picks a district
    }
    // stop if the screen closed or a district was picked while we waited
    if (!mounted || lat != null) return;
    setState(() {
      looking = false;
      fromPhone = here != null;
      lat = here?.latitude;
      lon = here?.longitude;
    });
  }

  Future<void> open(String link) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse(link),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('$e');
    }
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('खोल्न सकिएन। आफैं डायल गर्नुहोस्।')));
  }

  // 024520188 -> ०२४-५२०१८८, Kathmandu valley: ०१-४५११५५०
  String shown(String phone) {
    final code = RegExp(r'^01[4-6]').hasMatch(phone) ? 2 : 3;
    final digits = phone.split('').map((c) => nepali(int.parse(c))).toList();
    return '${digits.take(code).join()}-${digits.skip(code).join()}';
  }

  Widget card(Hospital h) {
    final km = distance(lat!, lon!, h.lat, h.lon);
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(h.name,
              style:
                  const TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
          Text(
              fromPhone
                  ? '${h.district} • करिब ${nepali(km.ceil())} कि.मी. (सिधा दूरी)'
                  : h.district,
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: bigButton(darkRed, Colors.white),
            onPressed: () => open('tel:${h.phone ?? '102'}'),
            icon: const Icon(Icons.call),
            label: Text(h.phone == null
                ? 'एम्बुलेन्स १०२'
                : shown(h.phone!)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => open(Uri.https('www.google.com', '/maps/search/', {
              'api': '1',
              'query': '${h.english}, Nepal',
            }).toString()),
            icon: const Icon(Icons.directions),
            label: const Text('नक्सामा हेर्नुहोस्'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: darkTeal,
        scrolledUnderElevation: 0,
        title: const Text('नजिकको अस्पताल',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (looking)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Expanded(child: Text('स्थान खोज्दै...')),
                ],
              ),
            ),
          if (!fromPhone) ...[
            if (!looking && lat == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('स्थान भेटिएन। जिल्ला छान्नुहोस्।'),
              ),
            DropdownButtonFormField<Hospital>(
              isExpanded: true,
              menuMaxHeight: 400,
              decoration: InputDecoration(
                labelText: 'जिल्ला',
                filled: true,
                fillColor: Colors.white,
                border: UnderlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              items: [
                for (final h in hospitals)
                  DropdownMenuItem(value: h, child: Text(h.district)),
              ],
              onChanged: (h) => setState(() {
                looking = false;
                lat = h!.lat;
                lon = h.lon;
              }),
            ),
            const SizedBox(height: 16),
          ],
          if (lat != null)
            for (final h in nearest(lat!, lon!)) card(h),
          const Text('तपाईंको स्थान हाम्रो सर्भरमा जाँदैन',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 15)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            style: bigButton(sun, darkTeal),
            onPressed: () => open('tel:102'),
            icon: const Icon(Icons.emergency),
            label: const Text('एम्बुलेन्स १०२'),
          ),
        ),
      ),
    );
  }
}
