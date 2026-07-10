import 'package:hive/hive.dart';
import '../models/user_model.dart';

class LocalUserRepository {
  late Box<UserModel> _usersBox;
  late Box<String> _preferencesBox;

  Future<void> init() async {
    _usersBox = Hive.box<UserModel>('users');
    _preferencesBox = Hive.box<String>('preferences');
  }

  Future<void> saveUser(UserModel user) async {
    await _usersBox.put(user.id, user);
    await _preferencesBox.put('currentUserId', user.id);
  }

  Future<UserModel?> getUserById(String userId) async {
    return _usersBox.get(userId);
  }

  Future<UserModel?> getCurrentUser() async {
    final userId = _preferencesBox.get('currentUserId');
    if (userId == null) return null;
    return _usersBox.get(userId);
  }

  Future<void> updateUser(UserModel user) async {
    await _usersBox.put(user.id, user);
  }

  Future<void> deleteUser(String userId) async {
    await _usersBox.delete(userId);
  }

  Future<void> logout() async {
    await _preferencesBox.delete('currentUserId');
  }

  Future<List<UserModel>> getAllUsers() async {
    return _usersBox.values.toList();
  }

  Future<void> setThemeMode(String mode) async {
    await _preferencesBox.put('themeMode', mode);
  }

  Future<String?> getThemeMode() async {
    return _preferencesBox.get('themeMode');
  }
}
