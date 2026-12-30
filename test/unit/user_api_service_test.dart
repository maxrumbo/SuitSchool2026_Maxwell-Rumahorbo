import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:suitmedia_mobile_test/data/services/user_api_service.dart';

void main() {
  group('UserApiService', () {
    test('sends page, per_page, and x-api-key header when configured', () async {
      late http.Request capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'page': 1,
            'per_page': 10,
            'total': 12,
            'total_pages': 2,
            'data': [
              {
                'id': 1,
                'email': 'george.bluth@reqres.in',
                'first_name': 'George',
                'last_name': 'Bluth',
                'avatar': 'https://reqres.in/img/faces/1-image.jpg',
              },
            ],
          }),
          200,
        );
      });

      final service = UserApiService(
        client: client,
        apiKey: 'test-key-123',
      );

      final result = await service.fetchUsers(page: 1, perPage: 10);

      expect(capturedRequest.url.path, '/api/users');
      expect(capturedRequest.url.queryParameters['page'], '1');
      expect(capturedRequest.url.queryParameters['per_page'], '10');
      expect(capturedRequest.headers['x-api-key'], 'test-key-123');
      expect(result.data, hasLength(1));
      expect(result.data.first.fullName, 'George Bluth');
    });

    test('omits x-api-key header when empty', () async {
      late http.Request capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'page': 1,
            'per_page': 10,
            'total': 0,
            'total_pages': 1,
            'data': <dynamic>[],
          }),
          200,
        );
      });

      final service = UserApiService(client: client, apiKey: '');
      await service.fetchUsers(page: 1);

      expect(capturedRequest.headers.containsKey('x-api-key'), isFalse);
    });

    test('throws ApiException on 401 unauthorized', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"Missing API key"}', 401),
      );
      final service = UserApiService(client: client, apiKey: 'invalid');

      expect(
        () => service.fetchUsers(page: 1),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('throws ApiException on 429 rate limit', () async {
      final client = MockClient(
        (_) async => http.Response('Too Many Requests', 429),
      );
      final service = UserApiService(client: client);

      expect(
        () => service.fetchUsers(page: 1),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 429),
        ),
      );
    });
  });
}
