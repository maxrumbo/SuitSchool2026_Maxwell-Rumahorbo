import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:suitmedia_mobile_test/data/models/user_model.dart';
import 'package:suitmedia_mobile_test/data/services/user_api_service.dart';
import 'package:suitmedia_mobile_test/providers/user_provider.dart';

Map<String, dynamic> _userJson(int id) => {
      'id': id,
      'email': 'user$id@reqres.in',
      'first_name': 'First$id',
      'last_name': 'Last$id',
      'avatar': 'https://reqres.in/img/faces/$id-image.jpg',
    };

void main() {
  group('UserProvider', () {
    test('preserves selectedUserName if name is unchanged and resets when changed',
        () {
      final provider = UserProvider(
        apiService: UserApiService(
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
      );

      provider.setUserName('Maxwell');
      expect(provider.userName, 'Maxwell');
      expect(provider.displaySelectedUserName, 'Selected User Name');

      provider.selectUser(
        const UserModel(
          id: 1,
          email: 'george.bluth@reqres.in',
          firstName: 'George',
          lastName: 'Bluth',
          avatar: '',
        ),
      );
      expect(provider.selectedUserName, 'George Bluth');
      expect(provider.displaySelectedUserName, 'George Bluth');

      // Returning with the same name (ignoring surrounding spaces) keeps selection
      provider.setUserName('  Maxwell  ');
      expect(provider.selectedUserName, 'George Bluth');

      // Changing to a different name resets selection
      provider.setUserName('John Doe');
      expect(provider.userName, 'John Doe');
      expect(provider.selectedUserName, isNull);
      expect(provider.displaySelectedUserName, 'Selected User Name');
    });

    test('loads page 1, paginates page 2, and keeps selected user on refresh',
        () async {
      final client = MockClient((request) async {
        final page = int.parse(request.url.queryParameters['page'] ?? '1');
        if (page == 1) {
          return http.Response(
            jsonEncode({
              'page': 1,
              'per_page': 10,
              'total': 12,
              'total_pages': 2,
              'data': List.generate(10, (i) => _userJson(i + 1)),
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'page': 2,
            'per_page': 10,
            'total': 12,
            'total_pages': 2,
            'data': [_userJson(11), _userJson(12)],
          }),
          200,
        );
      });

      final provider = UserProvider(
        apiService: UserApiService(client: client, apiKey: 'test-key'),
      );

      await provider.loadInitialUsers();
      expect(provider.users, hasLength(10));
      expect(provider.currentPage, 1);
      expect(provider.hasMore, isTrue);
      expect(provider.isEmpty, isFalse);

      await provider.loadNextPage();
      expect(provider.users, hasLength(12));
      expect(provider.currentPage, 2);
      expect(provider.hasMore, isFalse);

      // Select user, then pull to refresh
      provider.selectUser(provider.users.first);
      expect(provider.selectedUserName, 'First1 Last1');

      final refreshError = await provider.refreshUsers();
      expect(refreshError, isNull);
      expect(provider.users, hasLength(10));
      expect(provider.currentPage, 1);
      expect(provider.selectedUserName, 'First1 Last1');
    });

    test('sets empty state when API returns no users', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'page': 1,
            'per_page': 10,
            'total': 0,
            'total_pages': 1,
            'data': <dynamic>[],
          }),
          200,
        ),
      );

      final provider = UserProvider(
        apiService: UserApiService(client: client),
      );

      await provider.loadInitialUsers();
      expect(provider.users, isEmpty);
      expect(provider.isEmpty, isTrue);
      expect(provider.errorMessage, isNull);
    });

    test('keeps cached list and returns error message when refresh fails',
        () async {
      var callCount = 0;
      final client = MockClient((_) async {
        callCount++;
        if (callCount == 1) {
          return http.Response(
            jsonEncode({
              'page': 1,
              'per_page': 10,
              'total': 1,
              'total_pages': 1,
              'data': [_userJson(1)],
            }),
            200,
          );
        }
        return http.Response('Server Error', 500);
      });

      final provider = UserProvider(
        apiService: UserApiService(client: client),
      );

      await provider.loadInitialUsers();
      expect(provider.users, hasLength(1));

      final error = await provider.refreshUsers();
      expect(error, isNotNull);
      expect(provider.users, hasLength(1));
      expect(provider.errorMessage, isNull);
    });
  });
}
