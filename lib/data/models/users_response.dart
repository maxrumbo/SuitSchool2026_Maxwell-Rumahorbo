import 'user_model.dart';

class UsersResponse {
  const UsersResponse({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
    required this.data,
  });

  final int page;
  final int perPage;
  final int total;
  final int totalPages;
  final List<UserModel> data;

  bool get hasMore => page < totalPages;

  factory UsersResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final users = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(UserModel.fromJson)
            .toList()
        : <UserModel>[];

    return UsersResponse(
      page: (json['page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? users.length,
      total: (json['total'] as num?)?.toInt() ?? users.length,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      data: users,
    );
  }
}
