import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/apmc.dart';

/// Live port of APMCApi.kt — same data.gov.in "Variety-wise Daily Market
/// Prices" resource + API key the original Kotlin app used.
class ApmcService {
  static const String baseUrl = 'https://api.data.gov.in/resource/9ef84268-d588-465a-a308-a864a43d0070';
  static const String apiKey = '579b464db66ec23bdd000001987c65666f9c49656f0f9ef4fa3650e7';

  Future<ApmcResponse> getPrices({int limit = 500, String? district, String? commodity}) async {
    final params = <String, String>{
      'api-key': apiKey,
      'format': 'json',
      'offset': '0',
      'limit': '$limit',
    };
    if (district != null && district.trim().isNotEmpty) {
      params['filters[district]'] = district.trim();
    }
    if (commodity != null && commodity.trim().isNotEmpty) {
      params['filters[commodity]'] = commodity.trim();
    }

    final uri = Uri.parse(baseUrl).replace(queryParameters: params);
    final response = await http.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return ApmcResponse.fromJson(json);
    }
    throw ApmcServiceException('APMC service returned ${response.statusCode}');
  }
}

class ApmcServiceException implements Exception {
  final String message;
  ApmcServiceException(this.message);
  @override
  String toString() => message;
}
