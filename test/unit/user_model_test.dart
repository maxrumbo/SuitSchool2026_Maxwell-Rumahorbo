import 'package:flutter_test/flutter_test.dart';
import 'package:suitmedia_mobile_test/data/models/users_response.dart';

void main() {
  group('UsersResponse & UserModel', () {
    test('parses paginated reqres.in response correctly', () {
      final json = <String, dynamic>{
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
          {
            'id': 2,
            'email': 'janet.weaver@reqres.in',
            'first_name': 'Janet',
            'last_name': 'Weaver',
            'avatar': 'https://reqres.in/img/faces/2-image.jpg',
          },
        ],
      };

      final response = UsersResponse.fromJson(json);

      expect(response.page, 1);
      expect(response.perPage, 10);
      expect(response.total, 12);
      expect(response.totalPages, 2);
      expect(response.hasMore, isTrue);
      expect(response.data, hasLength(2));

      final first = response.data.first;
      expect(first.id, 1);
      expect(first.firstName, 'George');
      expect(first.lastName, 'Bluth');
      expect(first.fullName, 'George Bluth');
      expect(first.email, 'george.bluth@reqres.in');
      expect(first.avatar, 'https://reqres.in/img/faces/1-image.jpg');
    });

    test('handles empty data list and last page', () {
      final response = UsersResponse.fromJson({
        'page': 2,
        'per_page': 10,
        'total': 10,
        'total_pages': 2,
        'data': <dynamic>[],
      });

      expect(response.data, isEmpty);
      expect(response.hasMore, isFalse);
    });
  });
}
