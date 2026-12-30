import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/api_config.dart';
import '../models/users_response.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class UserApiService {
  UserApiService({
    http.Client? client,
    String? apiKey,
    String baseUrl = ApiConfig.baseUrl,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _apiKey = apiKey ?? ApiConfig.apiKey,
        _baseUrl = baseUrl;

  final http.Client _client;
  final bool _ownsClient;
  final String _apiKey;
  final String _baseUrl;

  Future<UsersResponse> fetchUsers({
    required int page,
    int perPage = ApiConfig.defaultPerPage,
  }) async {
    final uri = Uri.parse('$_baseUrl${ApiConfig.usersPath}').replace(
      queryParameters: {
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
    );

    final headers = <String, String>{
      'Accept': 'application/json',
      if (_apiKey.trim().isNotEmpty) 'x-api-key': _apiKey.trim(),
    };

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const ApiException('Unexpected response format from server.');
        }
        return UsersResponse.fromJson(decoded);
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw ApiException(
          'Unauthorized (${response.statusCode}). Please check your REQRES_API_KEY configuration.',
          statusCode: response.statusCode,
        );
      }

      if (response.statusCode == 429) {
        throw const ApiException(
          'Rate limit reached (429). Please try again shortly or provide your personal REQRES_API_KEY.',
          statusCode: 429,
        );
      }

      throw ApiException(
        'Failed to load users (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check your internet connection.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Unable to reach server. Please check your internet connection.',
      );
    } on FormatException {
      throw const ApiException('Invalid response received from server.');
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
