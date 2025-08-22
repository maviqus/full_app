import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:blocc/features/auth/data/models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUser();
  Future<void> clearUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const String _userKey = 'current_user';

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = jsonEncode(user.toJson());
      await prefs.setString(_userKey, userJson);
      print('User saved to SharedPreferences: ${user.displayName}');
    } catch (e) {
      print('Error saving user to SharedPreferences: $e');
      rethrow;
    }
  }

  @override
  Future<UserModel?> getUser() async {
    try {
      print('AuthLocalDataSource: Getting SharedPreferences instance...');
      final prefs = await SharedPreferences.getInstance();
      print('AuthLocalDataSource: Got SharedPreferences instance');
      final userJson = prefs.getString(_userKey);

      if (userJson != null) {
        print('AuthLocalDataSource: Found userJson');
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        final user = UserModel.fromJson(userMap);
        print('User loaded from SharedPreferences: ${user.displayName}');
        return user;
      }

      print('No user found in SharedPreferences');
      return null;
    } catch (e) {
      print('Error loading user from SharedPreferences: $e');
      return null;
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      print('User cleared from SharedPreferences');
    } catch (e) {
      print('Error clearing user from SharedPreferences: $e');
      rethrow;
    }
  }
}
