import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  static const _kCompanyId = 'company_id';
  static const _kBranchId = 'branch_id';
  static const _kBranchName = 'branch_name';
  static const _kToken = 'auth_token';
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
  }
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kToken);
  }
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
  }
}
