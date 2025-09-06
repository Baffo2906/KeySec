import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const _keyUserName = 'userName';
  static const _keyUserPhoto = 'userPhoto';

  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  static Future<void> setUserPhoto(File photo) async {
    final prefs = await SharedPreferences.getInstance();
    final directory = await getApplicationDocumentsDirectory();
    final profileDir = Directory('${directory.path}/profile');
    if (!await profileDir.exists()) {
      await profileDir.create(recursive: true);
    }
    final path = '${profileDir.path}/profile.jpg';
    await photo.copy(path);
    await prefs.setString(_keyUserPhoto, path);
  }

  static Future<String?> getUserPhotoPath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserPhoto);
  }
}
