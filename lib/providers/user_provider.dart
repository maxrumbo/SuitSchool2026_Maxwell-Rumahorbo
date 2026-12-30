import 'package:flutter/foundation.dart';

import '../core/constants/api_config.dart';
import '../data/models/user_model.dart';
import '../data/services/user_api_service.dart';

class UserProvider extends ChangeNotifier {
  UserProvider({
    UserApiService? apiService,
    int perPage = ApiConfig.defaultPerPage,
  })  : _apiService = apiService ?? UserApiService(),
        _perPage = perPage;

  final UserApiService _apiService;
  final int _perPage;

  String _userName = '';
  String? _selectedUserName;

  final List<UserModel> _users = [];
  int _currentPage = 0;
  int _totalPages = 1;
  bool _hasLoadedOnce = false;
  bool _isInitialLoading = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  String? _paginationErrorMessage;
  int _requestVersion = 0;

  String get userName => _userName;
  String? get selectedUserName => _selectedUserName;
  String get displaySelectedUserName =>
      _selectedUserName ?? 'Selected User Name';

  List<UserModel> get users => List.unmodifiable(_users);
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasLoadedOnce => _hasLoadedOnce;
  bool get isInitialLoading => _isInitialLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  String? get paginationErrorMessage => _paginationErrorMessage;

  bool get hasMore => _hasLoadedOnce && _currentPage < _totalPages;
  bool get isEmpty =>
      _hasLoadedOnce &&
      !_isInitialLoading &&
      _errorMessage == null &&
      _users.isEmpty;

  /// Updates the name entered on the First Screen.
  /// Keeps [selectedUserName] if the name is unchanged; resets it if changed.
  void setUserName(String name) {
    final trimmed = name.trim();
    if (trimmed != _userName) {
      _userName = trimmed;
      _selectedUserName = null;
    }
    notifyListeners();
  }

  void selectUser(UserModel user) {
    _selectedUserName = user.fullName;
    notifyListeners();
  }

  Future<void> loadInitialUsers({bool force = false}) async {
    if (!force &&
        (_isInitialLoading || (_hasLoadedOnce && _errorMessage == null))) {
      return;
    }

    final version = ++_requestVersion;
    _isInitialLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _paginationErrorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.fetchUsers(
        page: 1,
        perPage: _perPage,
      );
      if (version != _requestVersion) return;

      _users
        ..clear()
        ..addAll(response.data);
      _currentPage = response.page;
      _totalPages = response.totalPages;
      _hasLoadedOnce = true;
      _errorMessage = null;
    } on ApiException catch (e) {
      if (version != _requestVersion) return;
      _errorMessage = e.message;
    } catch (_) {
      if (version != _requestVersion) return;
      _errorMessage = 'Something went wrong while loading users.';
    } finally {
      if (version == _requestVersion) {
        _isInitialLoading = false;
        notifyListeners();
      }
    }
  }

  /// Refreshes the user list from page 1 while keeping [selectedUserName].
  /// Returns an error message when refresh fails with existing cached items.
  Future<String?> refreshUsers() async {
    final version = ++_requestVersion;
    _isRefreshing = true;
    _isLoadingMore = false;
    _paginationErrorMessage = null;
    notifyListeners();

    String? transientError;

    try {
      final response = await _apiService.fetchUsers(
        page: 1,
        perPage: _perPage,
      );
      if (version != _requestVersion) return null;

      _users
        ..clear()
        ..addAll(response.data);
      _currentPage = response.page;
      _totalPages = response.totalPages;
      _hasLoadedOnce = true;
      _errorMessage = null;
    } on ApiException catch (e) {
      if (version != _requestVersion) return null;
      if (_users.isEmpty) {
        _errorMessage = e.message;
      } else {
        transientError = e.message;
      }
    } catch (_) {
      if (version != _requestVersion) return null;
      const fallbackMessage = 'Failed to refresh users. Please try again.';
      if (_users.isEmpty) {
        _errorMessage = fallbackMessage;
      } else {
        transientError = fallbackMessage;
      }
    } finally {
      if (version == _requestVersion) {
        _isRefreshing = false;
        notifyListeners();
      }
    }

    return transientError;
  }

  Future<void> loadNextPage() async {
    if (_isInitialLoading || _isRefreshing || _isLoadingMore || !hasMore) {
      return;
    }

    final version = _requestVersion;
    final nextPage = _currentPage + 1;
    _isLoadingMore = true;
    _paginationErrorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.fetchUsers(
        page: nextPage,
        perPage: _perPage,
      );
      if (version != _requestVersion) return;

      final existingIds = _users.map((user) => user.id).toSet();
      final newUsers =
          response.data.where((user) => !existingIds.contains(user.id));

      _users.addAll(newUsers);
      _currentPage = response.page;
      _totalPages = response.totalPages;
    } on ApiException catch (e) {
      if (version != _requestVersion) return;
      _paginationErrorMessage = e.message;
    } catch (_) {
      if (version != _requestVersion) return;
      _paginationErrorMessage = 'Failed to load more users.';
    } finally {
      if (version == _requestVersion) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
