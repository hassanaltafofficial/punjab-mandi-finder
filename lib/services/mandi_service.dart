import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/mandi.dart';

const String _placeholderApiUrl = 'PASTE_YOUR_MOCKAPI_URL_HERE/mandis';

class MandiService {
  static String apiUrl = _placeholderApiUrl;

  static bool get isConfigured =>
      apiUrl.trim().isNotEmpty &&
      apiUrl != _placeholderApiUrl &&
      Uri.tryParse(apiUrl)?.hasScheme == true;

  // Shown in the grey status bar: method, status code and time taken.
  static String lastCall = 'No request yet';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  static T _check<T>(
    String verb,
    http.Response response,
    Stopwatch watch,
    T Function() onOk,
  ) {
    lastCall = '$verb ${response.statusCode} - ${watch.elapsedMilliseconds} ms';
    if (response.statusCode < 200 || response.statusCode > 299) {
      throw Exception('$verb failed (status ${response.statusCode})');
    }
    return onOk();
  }

  // GET /mandis
  static Future<List<Mandi>> getAll() async {
    final watch = Stopwatch()..start();
    final response = await http
        .get(Uri.parse(apiUrl))
        .timeout(const Duration(seconds: 15));
    return _check('GET', response, watch, () {
      final list = jsonDecode(response.body) as List;
      return list
          .map((item) => Mandi.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  // POST /mandis
  static Future<Mandi> create(Mandi mandi) async {
    final watch = Stopwatch()..start();
    final response = await http
        .post(
          Uri.parse(apiUrl),
          headers: _headers,
          body: jsonEncode(mandi.toJson()),
        )
        .timeout(const Duration(seconds: 15));
    return _check('POST', response, watch, () {
      return Mandi.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    });
  }

  // PUT /mandis/:id
  static Future<Mandi> update(Mandi mandi) async {
    final watch = Stopwatch()..start();
    final response = await http
        .put(
          Uri.parse('$apiUrl/${mandi.id}'),
          headers: _headers,
          body: jsonEncode(mandi.toJson()),
        )
        .timeout(const Duration(seconds: 15));
    return _check('PUT', response, watch, () {
      return Mandi.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    });
  }

  // DELETE /mandis/:id
  static Future<void> remove(String id) async {
    final watch = Stopwatch()..start();
    final response = await http
        .delete(Uri.parse('$apiUrl/$id'))
        .timeout(const Duration(seconds: 15));
    _check('DELETE', response, watch, () => null);
  }
}
