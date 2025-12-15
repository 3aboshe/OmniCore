import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datasources/api_service.dart';
import '../datasources/local/database.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiService: ApiService(Dio()),
    userDao: UserDao(AppDatabase.instance),
  });
});

class AuthRepository {
  final ApiService _apiService;
  final UserDao _userDao;

  AuthRepository({
    required ApiService apiService,
    required UserDao userDao,
  }) : _apiService = apiService,
       _userDao = userDao;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.login(email, password);

      if (response['user'] != null && response['accessToken'] != null) {
        final userData = response['user'];
        final user = User(
          id: userData['id'],
          organizationId: userData['organizationId'],
          email: userData['email'],
          firstName: userData['firstName'],
          lastName: userData['lastName'],
          accessToken: response['accessToken'],
          refreshToken: response['refreshToken'],
          lastLoginAt: DateTime.now(),
          isLoggedIn: true,
        );

        await _userDao.logoutAll();
        await _userDao.upsertUser(user);

        return {
          'success': true,
          'user': userData,
          'token': response['accessToken'],
        };
      }

      return {
        'success': false,
        'message': 'Invalid response from server',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.register(data);

      if (response['user'] != null && response['accessToken'] != null) {
        final userData = response['user'];
        final user = User(
          id: userData['id'],
          organizationId: userData['organizationId'],
          email: userData['email'],
          firstName: userData['firstName'],
          lastName: userData['lastName'],
          accessToken: response['accessToken'],
          refreshToken: response['refreshToken'],
          lastLoginAt: DateTime.now(),
          isLoggedIn: true,
        );

        await _userDao.upsertUser(user);

        return {
          'success': true,
          'user': userData,
          'token': response['accessToken'],
        };
      }

      return {
        'success': false,
        'message': 'Invalid response from server',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<User?> getCurrentUser() async {
    return await _userDao.getCurrentUser();
  }

  Future<void> logout() async {
    await _userDao.logoutAll();
  }

  Future<void> clearAllData() async {
    await _userDao.clearAllUsers();
  }
}
