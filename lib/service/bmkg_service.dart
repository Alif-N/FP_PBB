import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fp_pbb/model/earthquake_model.dart';
import 'package:fp_pbb/model/weather_model.dart';

class BmkgService {
  static const _tewsBase = 'https://data.bmkg.go.id/DataMKG/TEWS';
  static const _weatherBase = 'https://api.bmkg.go.id/publik/prakiraan-cuaca';

  final http.Client _client;
  BmkgService([http.Client? client]) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final res = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('BMKG merespons ${res.statusCode}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  /// Gempa terbaru (autogempa) — satu kejadian paling akhir.
  Future<Earthquake> latest() async {
    final json = await _getJson(Uri.parse('$_tewsBase/autogempa.json'));
    final gempa = json['Infogempa']?['gempa'] as Map<String, dynamic>?;
    if (gempa == null) throw Exception('Data gempa terbaru kosong');
    return Earthquake.fromJson(gempa);
  }

  List<Earthquake> _parseList(Map<String, dynamic> json) {
    final list = json['Infogempa']?['gempa'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Earthquake.fromJson)
        .toList();
  }

  Future<List<Earthquake>> majorRecent() async {
    final json = await _getJson(Uri.parse('$_tewsBase/gempaterkini.json'));
    return _parseList(json);
  }

  Future<List<Earthquake>> felt() async {
    final json = await _getJson(Uri.parse('$_tewsBase/gempadirasakan.json'));
    return _parseList(json);
  }

  Future<WeatherResult> weather(String adm4) async {
    final json = await _getJson(Uri.parse('$_weatherBase?adm4=$adm4'));
    return WeatherResult.fromJson(json);
  }
}
