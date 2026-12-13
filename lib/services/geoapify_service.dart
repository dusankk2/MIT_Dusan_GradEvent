import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/data/mock_data.dart';
import 'package:prvaapk/models/address_suggestion_model.dart';

/// Servis za automatsko predlaganje adresa pomocu Geoapify Autocomplete API-ja.
class GeoapifyService {
  GeoapifyService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<AddressSuggestion>> searchAddresses(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 3) return [];

    if (AppConstants.geoapifyApiKey.isNotEmpty) {
      try {
        final uri = Uri.parse(ApiEndpoints.geoapifyAutocomplete).replace(
          queryParameters: {
            'text': trimmed,
            'lang': 'sr',
            'limit': '5',
            'filter': 'countrycode:rs',
            'apiKey': AppConstants.geoapifyApiKey,
          },
        );
        final response = await _client.get(uri).timeout(AppConstants.apiTimeout);
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final features = (json['features'] as List?) ?? [];
          return features
              .map(
                (f) => AddressSuggestion.fromGeoapifyJson(
                  f as Map<String, dynamic>,
                ),
              )
              .toList();
        }
      } catch (_) {
        // Fallback na lokalnu listu predloga.
      }
    }

    await Future.delayed(const Duration(milliseconds: 180));
    final lower = trimmed.toLowerCase();
    final matches = MockData.noviSadAddresses
        .where((a) => a.formattedAddress.toLowerCase().contains(lower))
        .toList();

    if (matches.isNotEmpty) return matches;

    return [
      AddressSuggestion(
        formattedAddress: '$trimmed, Novi Sad, Srbija',
        street: trimmed,
        city: 'Novi Sad',
        latitude: 45.2671,
        longitude: 19.8335,
      ),
    ];
  }
}
