import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:prvaapk/consts/api_endpoints.dart';
import 'package:prvaapk/consts/app_constants.dart';
import 'package:prvaapk/services/api_exception.dart';
import 'package:prvaapk/services/token_storage_service.dart';

/// Centralni HTTP klijent za komunikaciju sa Node.js / Express REST API-jem.
/// Automatski dodaje `Authorization: Bearer <JWT>` zaglavlje za zasticene rute.
class ApiClient {
  ApiClient({
    required TokenStorageService tokenStorage,
    http.Client? httpClient,
    String? baseUrl,
  })  : _tokenStorage = tokenStorage,
        _client = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? ApiEndpoints.baseUrl;

  final TokenStorageService _tokenStorage;
  final http.Client _client;
  final String _baseUrl;

  Future<Map<String, String>> _buildHeaders({bool includeAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (includeAuth) {
      final token = await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('$_baseUrl$path');
    if (queryParams == null || queryParams.isEmpty) return uri;
    return uri.replace(queryParameters: queryParams);
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParams,
    bool auth = true,
  }) async {
    return _send(
      () async => _client
          .get(
            _buildUri(path, queryParams),
            headers: await _buildHeaders(includeAuth: auth),
          )
          .timeout(AppConstants.apiTimeout),
    );
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    return _send(
      () async => _client
          .post(
            _buildUri(path),
            headers: await _buildHeaders(includeAuth: auth),
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(AppConstants.apiTimeout),
    );
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    return _send(
      () async => _client
          .put(
            _buildUri(path),
            headers: await _buildHeaders(includeAuth: auth),
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(AppConstants.apiTimeout),
    );
  }

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    return _send(
      () async => _client
          .patch(
            _buildUri(path),
            headers: await _buildHeaders(includeAuth: auth),
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(AppConstants.apiTimeout),
    );
  }

  Future<dynamic> delete(
    String path, {
    bool auth = true,
  }) async {
    return _send(
      () async => _client
          .delete(
            _buildUri(path),
            headers: await _buildHeaders(includeAuth: auth),
          )
          .timeout(AppConstants.apiTimeout),
    );
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request();
      final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final message = decoded is Map<String, dynamic>
          ? (decoded['message'] ?? decoded['error'] ?? 'Greska na serveru')
              .toString()
          : 'Greska na serveru (${response.statusCode})';

      throw ApiException(message: message, statusCode: response.statusCode);
    } on SocketException {
      throw const ApiException(
        message: 'Nema konekcije sa serverom. Proverite mrezu.',
      );
    } on FormatException {
      throw const ApiException(
        message: 'Neispravan format odgovora sa servera.',
      );
    }
  }
}
