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
  static const _kUserType = 'auth_user_type';
  static const _kUserEmail = 'auth_user_email';
  static const _kUserPhone = 'user_phone';
  static const _kUserId = 'user_id';
  static const _kUserProfileImagePath = 'user_profile_image_path';
  static const _kUserProfileImageUrl = 'user_profile_image_url';
  static const _kGroupedMenusJson = 'grouped_menus_json';

  /// True when the user is in the customer portal (company + branch context).
  /// Set from [MainMenuPage] / StartGate; cleared on full logout.
  static const _kCustomerPortalSession = 'session_customer_portal';

  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  /// Forces Flutter's SharedPreferences cache to refresh from disk.
  /// Needed when native Android code updates SharedPreferences while Flutter is backgrounded.
  static Future<void> reload() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
  }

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

  static Future<void> saveBranch({
    required int id,
    required String name,
  }) async {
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

  static Future<void> saveUserType(String userType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserType, userType);
  }

  static Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserType);
  }

  static Future<void> clearUserType() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserType);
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

  static Future<void> saveUserPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserPhone, phone);
  }

  static Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserPhone);
  }

  static Future<void> clearUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserPhone);
  }

  static Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kUserId, userId);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kUserId)) return null;
    return prefs.getInt(_kUserId);
  }

  static Future<void> clearUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserId);
  }

  static Future<void> saveUserProfileImagePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserProfileImagePath, path);
  }

  static Future<String?> getUserProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserProfileImagePath);
  }

  static Future<void> clearUserProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserProfileImagePath);
  }

  static Future<void> saveUserProfileImageUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserProfileImageUrl, url);
  }

  static Future<String?> getUserProfileImageUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserProfileImageUrl);
  }

  static Future<void> clearUserProfileImageUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserProfileImageUrl);
  }

  static Future<void> saveGroupedMenusJson(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kGroupedMenusJson, json);
  }

  static Future<String?> getGroupedMenusJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kGroupedMenusJson);
  }

  static Future<void> clearGroupedMenusJson() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kGroupedMenusJson);
  }

  static Future<void> saveCustomerPortalSession(bool isCustomerPortal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCustomerPortalSession, isCustomerPortal);
  }

  /// Whether the last main-menu session was customer portal; `null` if unset.
  static Future<bool?> getCustomerPortalSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kCustomerPortalSession)) return null;
    return prefs.getBool(_kCustomerPortalSession);
  }

  static Future<void> clearCustomerPortalSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCustomerPortalSession);
  }
}
