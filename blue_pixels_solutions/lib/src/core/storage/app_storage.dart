import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Simple persistent storage wrapper for session artifacts.
/// Reasons for persistence:
/// - Supports auto-login across app relaunches (StartGate reads token/username/companyId)
/// - Preserves company/branch context between screens and sessions
class AppStorage {
  static const _kCompanyId = 'company_id';
  static const _kCompanyName = 'company_name';
  static const _kBranchId = 'branch_id';
  static const _kBranchName = 'branch_name';
  static const _kToken = 'auth_token';
  static const _kUserName = 'auth_user_name';
  static const _kUserEmail = 'auth_user_email';

  static const FlutterSecureStorage _secure = FlutterSecureStorage();
  static Future<void> saveCompanyId(int companyId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kCompanyId, companyId);
  }

  static Future<int?> getCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kCompanyId)) return null;
    return prefs.getInt(_kCompanyId);
  }

  static Future<void> clearCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCompanyId);
  }

  static Future<void> saveCompanyName(String companyName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCompanyName, companyName);
  }

  static Future<String?> getCompanyName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kCompanyName);
  }

  static Future<void> clearCompanyName() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCompanyName);
  }

  static Future<void> saveBranch({required int id, required String name}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kBranchId, id);
    await prefs.setString(_kBranchName, name);
  }
  static Future<int?> getBranchId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kBranchId);
  }
  static Future<String?> getBranchName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kBranchName);
  }
  static Future<void> clearBranch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kBranchId);
    await prefs.remove(_kBranchName);
  }

  static Future<void> saveToken(String token) async {
    await _secure.write(key: _kToken, value: token);
  }
  static Future<String?> getToken() async {
    return _secure.read(key: _kToken);
  }
  static Future<void> clearToken() async {
    await _secure.delete(key: _kToken);
  }

  static Future<void> saveUserName(String userName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserName, userName);
  }
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserName);
  }
  static Future<void> clearUserName() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserName);
  }

  static Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserEmail, email);
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserEmail);
  }

  static Future<void> clearUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserEmail);
  }
}
