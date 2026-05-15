// Dashboard screen.
//
// Notes:
// - Drawer menus are loaded dynamically from Finance module series.
// - Finance summary uses AccAccountDashboard with optional calendar month range.
import 'dart:async';

import 'package:flutter/material.dart';
import '../../auth/presentation/login_page.dart';
import '../../properties/presentation/properties_screen.dart';
import '../../notifications/presentation/notification_bell.dart';
import '../data/finance_dashboard_api.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/storage/app_storage.dart';
import '../../../ui/widgets/app_bottom_nav.dart';
import '../../../ui/widgets/app_card.dart';
import 'dashboard_drawer.dart';
import 'dashboard_menu_leaf.dart';
import 'menu_page.dart';
import '../../approvals/presentation/approvals_page.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import '../../user/data/user_api.dart';
import '../../user/domain/user_models.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

/// PascalCase DevExtreme load body for ASP.NET `DataSourceLoadOptions` binding.
/// Avoids Swagger defaults (`Take: 0`, `IsCountQuery: true`) that return empty `ResponseObject`.
Map<String, dynamic> _devExtremeSetModuleSeriesLoadBody() => <String, dynamic>{
      'Skip': 0,
      'Take': 500,
      'IsCountQuery': false,
      'IsSummaryQuery': false,
    };

class DashboardPage extends StatefulWidget {
  final String companyName;
  final String branchName;
  final int initialBottomNavIndex;

  const DashboardPage({
    super.key,
    required this.companyName,
    required this.branchName,
    this.initialBottomNavIndex = 0,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const MethodChannel _profileChannel = MethodChannel(
    'estatesuite/profile',
  );
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _bottomNavIndex;
  final Set<String> _expandedMenuIds = {'configurations'};
  bool _didShowWelcomePopup = false;
  String? _userName;
  String? _userEmail;
  String? _userPhone;
  String? _userProfileImagePath;
  String? _userProfileImageUrl;
  bool _menuLoading = false;
  bool _menuLoaded = false;
  List<MenuLeaf> _menuLeaves = const [];
  bool _dashboardLoading = false;
  String? _dashboardError;
  Map<String, dynamic> _dashboardData = const {};
  /// Calendar month for `AccAccountDashboard` DateFrom/DateTo (device-local calendar).
  DateTime _dashboardMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    _bottomNavIndex = widget.initialBottomNavIndex;
    _resumeObserver = _ResumeReloadObserver(_loadUser);
    WidgetsBinding.instance.addObserver(_resumeObserver);
    _loadUser();
    _loadFinanceDashboard();
    _ensureMenuLeaves();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWelcomeSideMessage();
    });
  }

  late final _ResumeReloadObserver _resumeObserver;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_resumeObserver);
    super.dispose();
  }

  Future<void> _loadUser() async {
    // Native EditProfileActivity can update SharedPreferences while Flutter is paused.
    // `shared_preferences` caches values, so reload before reading.
    await AppStorage.reload();
    final token = await AppStorage.getToken();
    final userId = await AppStorage.getUserId();

    // Fast fallback values.
    final name = await AppStorage.getUserName();
    final email = await AppStorage.getUserEmail();
    final phone = await AppStorage.getUserPhone();
    final imagePath = await AppStorage.getUserProfileImagePath();
    final imageUrl = await AppStorage.getUserProfileImageUrl();

    UserProfile? apiUser;
    if (token != null && token.isNotEmpty && userId != null && userId > 0) {
      try {
        apiUser = await const UserApi().getById(id: userId, token: token);
        if (apiUser.username.isNotEmpty) {
          await AppStorage.saveUserName(apiUser.username);
        }
        if (apiUser.email.isNotEmpty) {
          await AppStorage.saveUserEmail(apiUser.email);
        }
        // Phone can be edited locally in native Edit Profile; don't overwrite local edits
        // unless we have no local value yet.
        if ((phone ?? '').trim().isEmpty && apiUser.phoneNumber.isNotEmpty) {
          await AppStorage.saveUserPhone(apiUser.phoneNumber);
        }
        if (apiUser.profilePicture.isNotEmpty) {
          await AppStorage.saveUserProfileImageUrl(apiUser.profilePicture);
        }
      } catch (_) {
        // Keep fallback values when API fails.
      }
    }

    final newName = apiUser?.username.isNotEmpty == true
        ? apiUser!.username
        : name;
    final newEmail = apiUser?.email.isNotEmpty == true ? apiUser!.email : email;
    // Prefer locally stored phone (native edit) when present; otherwise API; else null.
    // Do not fall back to `phone` again when empty — that would always stay null/empty
    // and skip the API value.
    final String? newPhone;
    if (phone != null && phone.trim().isNotEmpty) {
      newPhone = phone.trim();
    } else if (apiUser != null && apiUser.phoneNumber.trim().isNotEmpty) {
      newPhone = apiUser.phoneNumber.trim();
    } else {
      newPhone = null;
    }
    final newImageUrl = apiUser?.profilePicture.isNotEmpty == true
        ? apiUser!.profilePicture
        : imageUrl;
    if (!mounted) return;
    setState(() {
      _userName = newName;
      _userEmail = newEmail;
      _userPhone = newPhone;
      _userProfileImagePath = imagePath;
      _userProfileImageUrl = newImageUrl;
    });
  }

  String _monthYearDashboardLabel() =>
      DateFormat('MMM yyyy').format(_dashboardMonth);

  (DateTime, DateTime) _dashboardDateRangeForMonth(DateTime m) {
    final y = m.year;
    final mo = m.month;
    final from = DateTime(y, mo, 1);
    final to = DateTime(y, mo + 1, 0, 23, 59, 59, 999);
    return (from, to);
  }

  Future<void> _pickDashboardMonth() async {
    final now = DateTime.now();
    final initial = DateTime(_dashboardMonth.year, _dashboardMonth.month, 15);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _dashboardMonth = DateTime(picked.year, picked.month),
    );
    await _loadFinanceDashboard();
  }

  Future<void> _loadFinanceDashboard() async {
    if (_dashboardLoading) {
      return;
    }
    setState(() {
      _dashboardLoading = true;
      _dashboardError = null;
    });
    try {
      final token = await AppStorage.getToken();
      final companyId = await AppStorage.getCompanyId();
      if (token == null ||
          token.isEmpty ||
          companyId == null ||
          companyId <= 0) {
        if (!mounted) {
          return;
        }
        setState(() => _dashboardData = const {});
        return;
      }
      final range = _dashboardDateRangeForMonth(_dashboardMonth);
      final dashboard = await const FinanceDashboardApi().fetchDashboard(
        token: token,
        companyId: companyId,
        dateFrom: range.$1,
        dateTo: range.$2,
      );
      final realEstate = await const FinanceDashboardApi().fetchRealEstate(
        token: token,
        companyId: companyId,
        dateFrom: range.$1,
        dateTo: range.$2,
      );

      // Keep both payloads so the UI can pull values from either response.
      final data = <String, dynamic>{
        ...dashboard,
        'realEstate': realEstate,
      };
      if (!mounted) {
        return;
      }
      setState(() => _dashboardData = data);
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _dashboardError = '$e');
    } finally {
      if (mounted) {
        setState(() => _dashboardLoading = false);
      }
    }
  }

  Future<void> _logout() async {
    await AppStorage.clearToken();
    await AppStorage.clearCompanyId();
    await AppStorage.clearCompanyName();
    await AppStorage.clearBranch();
    await AppStorage.clearUserName();
    await AppStorage.clearUserType();
    await AppStorage.clearUserEmail();
    await AppStorage.clearUserPhone();
    await AppStorage.clearUserProfileImagePath();
    await AppStorage.clearUserProfileImageUrl();
    await AppStorage.clearUserId();
    await AppStorage.clearGroupedMenusJson();
    await AppStorage.clearCustomerPortalSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginPage(tenantId: AppConfig.tenantId),
      ),
      (route) => false,
    );
  }

  Future<void> _reloadMenuLeaves() async {
    if (!mounted) return;
    setState(() {
      _menuLoaded = false;
      _menuLoading = false;
    });
    await _ensureMenuLeaves();
  }

  Future<void> _ensureMenuLeaves() async {
    if (_menuLoaded || _menuLoading) return;

    setState(() => _menuLoading = true);
    try {
      final companyId = await AppStorage.getCompanyId();
      final token = await AppStorage.getToken();
      final userName = await AppStorage.getUserName();

      if (companyId == null || token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() {
          _menuLeaves = const [];
          _menuLoaded = true;
        });
        return;
      }

      // Real module list comes from Finance SetModuleSeries endpoint.
      final uri = Uri.parse(
        '${AppConfig.apiBaseUrl}/api/SetModuleSeries/getbycompanyid/$companyId',
      );
      final res = await http.post(
        uri,
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'X-Tenant-Id': AppConfig.tenantId,
          if (userName != null && userName.trim().isNotEmpty)
            'X-User-Name': userName.trim(),
        },
        body: jsonEncode(_devExtremeSetModuleSeriesLoadBody()),
      );
      if (res.statusCode != 200) {
        throw Exception('SetModuleSeries HTTP ${res.statusCode}');
      }
      final body = jsonDecode(res.body);
      dynamic obj = body;
      if (body is Map && body.containsKey('responseObject')) {
        obj = body['responseObject'];
      }
      if (body is Map && body.containsKey('ResponseObject')) {
        obj = body['ResponseObject'];
      }
      final List<MenuLeaf> leaves;
      if (obj is List) {
        leaves = obj
            .whereType<Map>()
            .map((e) => MenuLeaf.fromJson(Map<String, dynamic>.from(e)))
            .where(
              (m) =>
                  m.id > 0 &&
                  m.menuName.trim().isNotEmpty &&
                  m.controllerName.trim().isNotEmpty,
            )
            .toList();
      } else {
        leaves = const [];
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _menuLeaves = leaves;
        _menuLoaded = true;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _menuLeaves = const [];
        _menuLoaded = true;
      });
    } finally {
      if (mounted) {
        setState(() => _menuLoading = false);
      }
    }
  }

  Future<void> _openMenuByLeaf(MenuLeaf leaf) async {
    // Close the drawer immediately for a responsive feel.
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.of(context).pop();
    }

    final token = await AppStorage.getToken();
    final branchId = await AppStorage.getBranchId();
    final companyId = await AppStorage.getCompanyId();
    if (token == null || token.isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session expired. Please login again.')),
      );
      return;
    }
    if (companyId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No company selected. Please re-login.')),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MenuPage(
          title: leaf.menuName,
          controllerName: leaf.controllerName,
          companyId: companyId,
          menuId: leaf.id,
          // SysMenuDto doesn't include per-menu CRUD permissions in this endpoint.
          canCreate: true,
          canRead: true,
          canUpdate: true,
          canDelete: true,
          token: token,
          branchId: branchId,
        ),
      ),
    );
  }

  Future<void> _openApprovals() async {
    // Close the drawer immediately for a responsive feel.
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.of(context).pop();
    }
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ApprovalsPage()));
  }

  Future<void> _openEditProfile() async {
    try {
      final ok = await _profileChannel
          .invokeMethod<bool>('openEditProfile', <String, dynamic>{
            'username': _userName ?? '',
            'email': _userEmail ?? '',
            'phone': _userPhone ?? '',
            'profileImagePath': _userProfileImagePath ?? '',
          });
      if (!mounted) return;
      if (ok != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open Edit Profile')),
        );
        return;
      }
      // Native screen opened; refresh profile from storage + API after return.
      // (Resume observer also reloads; this covers fast returns.)
      await _loadUser();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Edit Profile failed: $e')));
    }
  }

  void _showWelcomeSideMessage() {
    if (!mounted || _didShowWelcomePopup) return;
    _didShowWelcomePopup = true;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'welcome',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) {
        return SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 10, right: 12, left: 56),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.companyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        widget.branchName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.surfaceWhite,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.cardBackground,
        elevation: 0,
        titleSpacing: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryBlue, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppColors.cardBackground),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          children: [
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Container(
                  color: Colors.white,
                  alignment: Alignment.center,
                  child: ClipRect(
                    child: Align(
                      alignment: Alignment.center,
                      widthFactor: 0.78,
                      heightFactor: 0.78,
                      child: Image.asset(
                        'assets/images/estatesuite_logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stack) => const Icon(
                          Icons.apartment,
                          size: 18,
                          color: Colors.teal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'ESTATESUITE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: const [NotificationBell(), SizedBox(width: 6)],
      ),
      drawer: DashboardDrawer(
        companyName: widget.companyName,
        branchName: widget.branchName,
        userName: _userName,
        userEmail: _userEmail,
        userProfileImagePath: _userProfileImagePath,
        userProfileImageUrl: _userProfileImageUrl,
        onLogout: _logout,
        onOpenApprovals: _openApprovals,
        expandedIds: _expandedMenuIds,
        menuLeaves: _menuLeaves,
        menuLoading: _menuLoading,
        onOpenLeaf: _openMenuByLeaf,
        onToggleExpand: (id) {
          setState(() {
            if (_expandedMenuIds.contains(id)) {
              _expandedMenuIds.remove(id);
            } else {
              _expandedMenuIds.add(id);
            }
          });
        },
        onReloadMenus: _reloadMenuLeaves,
        profileAvatarBuilder:
            ({required imageUrl, required imagePath, required size}) {
              return _ProfileAvatar(
                imageUrl: imageUrl,
                imagePath: imagePath,
                size: size,
              );
            },
      ),
      backgroundColor: AppColors.surfaceWhite,
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    if (_bottomNavIndex == 2) {
      return const Center(
        child: Text('Activity', style: TextStyle(fontSize: 18)),
      );
    }
    if (_bottomNavIndex == 3) {
      return _ProfileView(
        userName: _userName,
        userEmail: _userEmail,
        userPhone: _userPhone,
        userProfileImagePath: _userProfileImagePath,
        userProfileImageUrl: _userProfileImageUrl,
        onLogout: _logout,
        onEditProfile: _openEditProfile,
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 104),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_dashboardLoading || _dashboardError != null) ...[
            const SizedBox(height: kSpaceSM),
            _AnimatedReveal(delayMs: 40, child: _buildDashboardStatus()),
          ],
          const SizedBox(height: kSpaceMD),
          _AnimatedReveal(
            delayMs: 70,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: _SectionHeader(title: 'Finance dashboard'),
                ),
                TextButton.icon(
                  onPressed: _pickDashboardMonth,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  icon: const Icon(
                    Icons.calendar_month,
                    size: 22,
                    color: AppColors.primaryBlue,
                  ),
                  label: Text(
                    _monthYearDashboardLabel(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: kSpaceSM),
          _AnimatedReveal(delayMs: 100, child: _buildSummaryGrid()),
          if (!_dashboardLoading &&
              _dashboardError == null &&
              _dashboardData.isEmpty) ...[
            const SizedBox(height: kSpaceLG),
            const _AnimatedReveal(delayMs: 130, child: _LiveDataEmptyCard()),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryGrid() {
    final cash = _dashboardText(const [
      'CashBalance',
      'BankBalance',
      'TotalCash',
      'CashAndBank',
      'Balance',
      // RealEstate dashboard KPI
      'NetCashMtd',
      'NetCashRange',
    ], fallback: '-');
    final receivable = _dashboardText(const [
      'Receivable',
      'Receivables',
      'TotalReceivable',
      'OutstandingReceivable',
      'CustomerBalance',
      // AccAccountDashboard/dashboard -> Statistics
      'OutstandingReceivables',
    ], fallback: '-');
    final payable = _dashboardText(const [
      'Payable',
      'Payables',
      'TotalPayable',
      'OutstandingPayable',
      'VendorBalance',
      // AccAccountDashboard/dashboard -> Statistics
      'OutstandingPayables',
    ], fallback: '-');
    final pending = _dashboardText(const [
      'PendingApprovals',
      'Approvals',
      'PendingDocuments',
      'PendingCount',
      // AccAccountDashboard/dashboard -> Statistics
      'UnreconciledMoveLines',
      'UnreconciledBankItems',
    ], fallback: '-');
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Cash / Bank',
                value: cash,
                subtitle: 'Net cash (MTD)',
                accentColor: AppColors.primaryBlue,
                icon: Icons.account_balance_wallet_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Receivable',
                value: receivable,
                subtitle: 'Outstanding',
                accentColor: AppColors.primaryDark,
                icon: Icons.call_received_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Payable',
                value: payable,
                subtitle: 'Outstanding',
                accentColor: AppColors.accent,
                icon: Icons.call_made_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Approvals',
                value: pending,
                subtitle: 'Pending workflow',
                accentColor: AppColors.primaryDark,
                icon: Icons.fact_check_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDashboardStatus() {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          if (_dashboardLoading)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryBlue,
              ),
            )
          else
            const Icon(
              Icons.info_outline_rounded,
              color: AppColors.warningAmber,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _dashboardLoading
                  ? 'Loading finance dashboard data...'
                  : _dashboardError!,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 12.5,
              ),
            ),
          ),
          if (!_dashboardLoading)
            IconButton(
              onPressed: _loadFinanceDashboard,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Reload',
            ),
        ],
      ),
    );
  }

  String _dashboardText(List<String> keys, {required String fallback}) {
    for (final key in keys) {
      final value = _findDashboardValue(_dashboardData, key.toLowerCase());
      if (value != null && '$value'.trim().isNotEmpty && '$value' != 'null') {
        return _formatDashboardValue(value);
      }
    }
    return fallback;
  }

  dynamic _findDashboardValue(dynamic node, String key) {
    if (node is Map) {
      for (final entry in node.entries) {
        if ('${entry.key}'.toLowerCase() == key) {
          return entry.value;
        }
      }
      for (final entry in node.entries) {
        final found = _findDashboardValue(entry.value, key);
        if (found != null) {
          return found;
        }
      }
    } else if (node is List) {
      for (final item in node) {
        final found = _findDashboardValue(item, key);
        if (found != null) {
          return found;
        }
      }
    }
    return null;
  }

  String _formatDashboardValue(dynamic value) {
    if (value is num) {
      if (value.abs() >= 1000000) {
        return '${(value / 1000000).toStringAsFixed(1)}M';
      }
      if (value.abs() >= 1000) {
        return '${(value / 1000).toStringAsFixed(1)}k';
      }
      if (value == value.roundToDouble()) {
        return value.toInt().toString();
      }
      return value.toStringAsFixed(2);
    }
    return '$value';
  }

  Widget _buildBottomNav() {
    return AppBottomNav(
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      items: [
        AppBottomNavItemData(
          icon: Icons.dashboard_rounded,
          label: 'Dashboard',
          selected: _bottomNavIndex == 0,
          onTap: () => setState(() => _bottomNavIndex = 0),
        ),
        AppBottomNavItemData(
          icon: Icons.home_work_rounded,
          label: 'My Property',
          selected: _bottomNavIndex == 1,
          onTap: () async {
            setState(() => _bottomNavIndex = 1);
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PropertiesScreen(
                  companyName: widget.companyName,
                  branchName: widget.branchName,
                ),
              ),
            );
            if (!mounted) return;
            setState(() => _bottomNavIndex = 0);
          },
        ),
        AppBottomNavItemData(
          icon: Icons.history_rounded,
          label: 'Activity',
          selected: _bottomNavIndex == 2,
          onTap: () => setState(() => _bottomNavIndex = 2),
        ),
        AppBottomNavItemData(
          icon: Icons.person_rounded,
          label: 'Profile',
          selected: _bottomNavIndex == 3,
          onTap: () => setState(() => _bottomNavIndex = 3),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color accentColor;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.accentColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

class _LiveDataEmptyCard extends StatelessWidget {
  const _LiveDataEmptyCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: const [
          Icon(Icons.cloud_sync_rounded, color: AppColors.primaryBlue),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'No live dashboard values were returned by the Finance API for this company.',
              style: TextStyle(color: AppColors.primaryDark, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedReveal extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _AnimatedReveal({required this.child, this.delayMs = 0});

  @override
  State<_AnimatedReveal> createState() => _AnimatedRevealState();
}

class _AnimatedRevealState extends State<_AnimatedReveal> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
      if (!mounted) return;
      setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      offset: _visible ? Offset.zero : const Offset(0, 0.08),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        opacity: _visible ? 1 : 0,
        child: widget.child,
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final String? userProfileImagePath;
  final String? userProfileImageUrl;
  final Future<void> Function() onLogout;
  final Future<void> Function() onEditProfile;

  const _ProfileView({
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.userProfileImagePath,
    required this.userProfileImageUrl,
    required this.onLogout,
    required this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceWhite,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Text(
              'Profile',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.borderSubtle,
                          AppColors.surfaceWhite,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.cardBackground,
                      child: _ProfileAvatar(
                        imageUrl: userProfileImageUrl,
                        imagePath: userProfileImagePath,
                        size: 84,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    (userName == null || userName!.trim().isEmpty)
                        ? 'User'
                        : userName!.trim(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (userEmail == null || userEmail!.trim().isEmpty)
                        ? ''
                        : userEmail!.trim(),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.mutedText,
                    ),
                  ),
                  if (userPhone != null && userPhone!.trim().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      userPhone!.trim(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Only one Edit Profile entry (in the list below).
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: const [
                  _ProfileStatRow(label: 'Properties', value: '24'),
                  SizedBox(height: 8),
                  _ProfileStatRow(label: 'Deals', value: '12'),
                  SizedBox(height: 8),
                  _ProfileStatRow(label: 'Tasks', value: '5'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _ProfileSectionHeader(title: 'ACCOUNT'),
            _ProfileMenuItem(
              icon: Icons.person_outline,
              label: 'Edit Profile',
              onTap: () async => onEditProfile(),
            ),
            const _ProfileMenuItem(
              icon: Icons.notifications_none_rounded,
              label: 'Notifications',
            ),
            const SizedBox(height: 12),
            const _ProfileSectionHeader(title: 'BUSINESS'),
            const _ProfileMenuItem(
              icon: Icons.apartment_rounded,
              label: 'My Properties',
            ),
            const _ProfileMenuItem(
              icon: Icons.bookmark_border_rounded,
              label: 'Saved Properties',
            ),
            const _ProfileMenuItem(
              icon: Icons.insert_chart_outlined_rounded,
              label: 'Reports',
            ),
            const SizedBox(height: 12),
            const _ProfileSectionHeader(title: 'SUPPORT'),
            const _ProfileMenuItem(
              icon: Icons.help_outline_rounded,
              label: 'Help Center',
            ),
            const _ProfileMenuItem(
              icon: Icons.support_agent_rounded,
              label: 'Contact Support',
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                await onLogout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warningAmber,
                foregroundColor: AppColors.cardBackground,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileStatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

class _ProfileSectionHeader extends StatelessWidget {
  final String title;

  const _ProfileSectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: AppColors.mutedText,
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ProfileMenuItem({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primaryBlue, size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(fontSize: 14, color: AppColors.primaryDark),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.mutedText,
        size: 20,
      ),
      onTap: onTap ?? () {},
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? imagePath;
  final double size;

  const _ProfileAvatar({
    required this.imageUrl,
    required this.imagePath,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final url = (imageUrl ?? '').trim();
    if (url.isNotEmpty &&
        (url.startsWith('http://') || url.startsWith('https://'))) {
      return ClipOval(
        child: Image(
          image: CachedNetworkImageProvider(url),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.person_rounded,
            size: size * 0.55,
            color: AppColors.mutedText,
          ),
        ),
      );
    }
    final path = (imagePath ?? '').trim();
    if (path.isNotEmpty) {
      try {
        final file = File(path);
        return ClipOval(
          child: Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.person_rounded,
              size: size * 0.55,
              color: AppColors.mutedText,
            ),
          ),
        );
      } catch (_) {
        // Fall through to default icon.
      }
    }
    return Icon(
      Icons.person_rounded,
      size: size * 0.55,
      color: AppColors.warningAmber,
    );
  }
}

class _ResumeReloadObserver with WidgetsBindingObserver {
  final Future<void> Function() onResume;

  _ResumeReloadObserver(this.onResume);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // `didChangeAppLifecycleState` is synchronous; we cannot await here.
      // Defer until after the next frame so native Android can finish flushing
      // SharedPreferences after EditProfileActivity, then run the async reload.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(onResume());
      });
    }
  }
}
