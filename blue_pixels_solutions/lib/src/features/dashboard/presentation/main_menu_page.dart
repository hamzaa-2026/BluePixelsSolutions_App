// Main Menu screen (grid) shown before the dashboard.
//
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/app_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../ui/widgets/app_card.dart';
import 'dashboard_page.dart';
import 'dashboard_menu_leaf.dart';
import 'menu_page.dart';
import '../../stakeholders/presentation/stakeholder_registration_page.dart';
import '../../auth/domain/login_models.dart';
import '../../approvals/presentation/approvals_page.dart';

class MainMenuPage extends StatefulWidget {
  final String companyName;
  final String branchName;

  const MainMenuPage({
    super.key,
    required this.companyName,
    required this.branchName,
  });

  @override
  State<MainMenuPage> createState() => _MainMenuPageState();
}

class _MainMenuPageState extends State<MainMenuPage> {
  bool _loading = false;
  String? _error;
  List<MenuLeaf> _leaves = const [];

  static const _cPrimary = Color(0xFF2563EB);
  static const _cPrimary2 = Color(0xFF7C3AED);

  static const List<_CustomerMenuGroup> _customerGroups = [
    _CustomerMenuGroup(
      title: 'Leasing',
      icon: Icons.home_work_rounded,
      items: [
        _CustomerMenuItem(
          title: 'Reservations',
          controllerName: 'LeaseReservation',
          icon: Icons.event_available_rounded,
        ),
        _CustomerMenuItem(
          title: 'Lease Contracts',
          controllerName: 'LeaseContract',
          icon: Icons.description_rounded,
        ),
      ],
    ),
    _CustomerMenuGroup(
      title: 'Finance',
      icon: Icons.receipt_long_rounded,
      items: [
        _CustomerMenuItem(
          title: 'Invoices',
          controllerName: 'LeaseInvoice',
          icon: Icons.request_quote_rounded,
        ),
        _CustomerMenuItem(
          title: 'Receipts',
          controllerName: 'LeaseReceipt',
          icon: Icons.payments_rounded,
        ),
        _CustomerMenuItem(
          title: 'Payments',
          controllerName: 'AccAccountPayment',
          icon: Icons.account_balance_wallet_rounded,
        ),
      ],
    ),
    _CustomerMenuGroup(
      title: 'Support',
      icon: Icons.support_agent_rounded,
      items: [
        _CustomerMenuItem(
          title: 'Service Requests',
          controllerName: 'FMServiceRequest',
          icon: Icons.handyman_rounded,
          canCreate: true,
        ),
        _CustomerMenuItem(
          title: 'Maintenance',
          controllerName: 'FAMaintenance',
          icon: Icons.build_circle_rounded,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    final isCustomerPortal = widget.branchName.trim().isNotEmpty;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await AppStorage.saveCustomerPortalSession(isCustomerPortal);
    });
    if (!isCustomerPortal) {
      _loadMenus();
    }
  }

  List<MenuLeaf> _flattenGroupedMenus(List<GroupMenu> groupedMenusList) {
    final List<MenuLeaf> leaves = <MenuLeaf>[];
    for (final g in groupedMenusList) {
      // Add a group header as a top-level tile.
      if (g.id > 0 && g.menuName.trim().isNotEmpty) {
        leaves.add(
          MenuLeaf(
            id: g.id,
            menuName: g.menuName.trim(),
            parentId: 0,
            controllerName: '#',
          ),
        );
      }
      // Add submenus as children of the group.
      for (final s in g.sysSubMenu) {
        if (s.id <= 0 || s.menuName.trim().isEmpty) continue;
        leaves.add(
          MenuLeaf(
            id: s.id,
            menuName: s.menuName.trim(),
            parentId: g.id,
            controllerName: s.controllerName.trim(),
          ),
        );
      }
    }
    return leaves;
  }

  Future<void> _loadMenus() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Customer users currently do not receive configured groupedMenusList
      // from auth, so the customer portal menu is defined from real Finance
      // controllers and the list screens load live API data.
      final savedGroupedJson = await AppStorage.getGroupedMenusJson();
      if (savedGroupedJson != null && savedGroupedJson.trim().isNotEmpty) {
        final dynamic decoded = jsonDecode(savedGroupedJson);
        if (decoded is List) {
          final groups = decoded
              .whereType<Map>()
              .map((e) => GroupMenu.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          final localLeaves = _flattenGroupedMenus(groups);
          if (localLeaves.isNotEmpty) {
            if (!mounted) return;
            setState(() => _leaves = localLeaves);
            return;
          }
        }
      }

      if (!mounted) return;
      setState(() => _leaves = const []);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<MenuLeaf> get _topLevel {
    // Backend data isn't always consistent about parentId values.
    // Treat 0/null/negative as "top-level" so menus still show up.
    final top = _leaves.where((m) => m.parentId <= 0).toList()
      ..sort(
        (a, b) => a.menuName.toLowerCase().compareTo(b.menuName.toLowerCase()),
      );
    // If everything has a parentId, fall back to showing all leaves.
    return top.isNotEmpty
        ? top
        : (_leaves.toList()..sort(
            (a, b) =>
                a.menuName.toLowerCase().compareTo(b.menuName.toLowerCase()),
          ));
  }

  Future<void> _open(MenuLeaf leaf) async {
    final token = await AppStorage.getToken();
    final branchId = await AppStorage.getBranchId();
    final companyId = await AppStorage.getCompanyId();
    if (!mounted) return;

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session expired. Please login again.')),
      );
      return;
    }

    // Group tile: drill down to its children instead of opening MenuPage.
    if (leaf.controllerName.trim().isEmpty ||
        leaf.controllerName.trim() == '#') {
      final children = _leaves.where((m) => m.parentId == leaf.id).toList()
        ..sort(
          (a, b) =>
              a.menuName.toLowerCase().compareTo(b.menuName.toLowerCase()),
        );
      if (children.isNotEmpty) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => _MenuGroupPage(
              title: leaf.menuName,
              companyName: widget.companyName,
              branchName: widget.branchName,
              items: children,
              token: token,
              companyId: companyId,
              branchId: branchId,
            ),
          ),
        );
        return;
      }
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MenuPage(
          title: leaf.menuName,
          controllerName: leaf.controllerName,
          // Admin login may not have a company context; pass 0 instead of blocking.
          companyId: companyId ?? 0,
          menuId: leaf.id,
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

  IconData _iconFor(MenuLeaf leaf) {
    final n = leaf.menuName.toLowerCase();
    final c = leaf.controllerName.toLowerCase();
    if (n.contains('calendar') || c.contains('calendar')) {
      return Icons.calendar_month_rounded;
    }
    if (n.contains('project') || c.contains('project')) {
      return Icons.apartment_rounded;
    }
    if (n.contains('note') || c.contains('note')) {
      return Icons.sticky_note_2_rounded;
    }
    if (n.contains('contact') || c.contains('contact')) {
      return Icons.perm_contact_calendar_rounded;
    }
    if (n.contains('attendance') || c.contains('attendance')) {
      return Icons.fact_check_rounded;
    }
    if (n.contains('help') || c.contains('helpdesk')) {
      return Icons.support_agent_rounded;
    }
    if (n.contains('real') || c.contains('real')) {
      return Icons.home_work_rounded;
    }
    if (n.contains('message') || c.contains('message')) {
      return Icons.chat_bubble_rounded;
    }
    if (n.contains('portal') || c.contains('portal')) return Icons.apps_rounded;
    if (n.contains('time') || c.contains('time')) {
      return Icons.timelapse_rounded;
    }
    return Icons.grid_view_rounded;
  }

  Color _tileColor(int index) {
    const palette = <Color>[
      Color(0xFFE85D75),
      Color(0xFFF3B23E),
      Color(0xFF34D399),
      Color(0xFFFB923C),
      Color(0xFF64748B),
      Color(0xFF14B8A6),
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final top = _topLevel;
    const customerGroups = _customerGroups;
    final isCustomerPortal = widget.branchName.trim().isNotEmpty;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridCrossAxisCount = screenWidth < 380
        ? 2
        : (screenWidth < 520 ? 3 : 4);
    // A more premium tile size (less cramped than 3/4 columns).
    final gridChildAspectRatio = screenWidth < 380 ? 1.05 : 1.08;
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _cPrimary,
        foregroundColor: AppColors.cardBackground,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: _cPrimary,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        title: const Text(''),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => DashboardPage(
                    companyName: widget.companyName,
                    branchName: widget.branchName,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.dashboard_rounded),
            tooltip: 'Dashboard',
          ),
          IconButton(
            onPressed: _loading ? null : _loadMenus,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reload menus',
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Premium gradient header backdrop.
            Container(
              height: 190,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_cPrimary, _cPrimary2],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
            ),
            // Subtle overlay for depth.
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.10,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        colors: [Colors.white, Colors.transparent],
                        radius: 1.2,
                        center: Alignment(-0.65, -0.9),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    widget.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.cardBackground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (widget.branchName.trim().isNotEmpty)
                    Text(
                      widget.branchName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.cardBackground.withValues(alpha: 0.88),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 14),
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.grid_view_rounded,
                          color: AppColors.primaryBlue,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Quick modules',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        if (_loading)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryBlue,
                            ),
                          )
                        else
                          IconButton(
                            onPressed: _loadMenus,
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: AppColors.mutedText,
                            ),
                            tooltip: 'Reload',
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_error != null)
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.warningAmber,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          TextButton(
                            onPressed: _loadMenus,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _loading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryBlue,
                            ),
                          )
                        : isCustomerPortal
                            ? GridView.builder(
                                  padding: const EdgeInsets.only(bottom: 18),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: gridCrossAxisCount,
                                        mainAxisSpacing: 14,
                                        crossAxisSpacing: 14,
                                        childAspectRatio: gridChildAspectRatio,
                                      ),
                                  itemCount: customerGroups.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index == 0) {
                                      return _MenuTile(
                                        label: 'Dashboard',
                                        color: AppColors.primaryBlue,
                                        icon: Icons.dashboard_rounded,
                                        onTap: () {
                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) => DashboardPage(
                                                companyName: widget.companyName,
                                                branchName: widget.branchName,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    }
                                    final group = customerGroups[index - 1];
                                    final color = _tileColor(index - 1);
                                    return _MenuTile(
                                      label: group.title,
                                      color: color,
                                      icon: group.icon,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                _CustomerMenuGroupPage(
                                                  group: group,
                                                  companyName:
                                                      widget.companyName,
                                                  branchName: widget.branchName,
                                                ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                            : (top.isEmpty
                                    ? _EmptyMenuState(
                                        onOpenDashboard: () {
                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) => DashboardPage(
                                                companyName: widget.companyName,
                                                branchName: widget.branchName,
                                              ),
                                            ),
                                          );
                                        },
                                        onOpenApprovals: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const ApprovalsPage(),
                                            ),
                                          );
                                        },
                                        onOpenStakeholder: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const StakeholderRegistrationPage(),
                                            ),
                                          );
                                        },
                                      )
                                    : GridView.builder(
                                        padding: const EdgeInsets.only(
                                          bottom: 18,
                                        ),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount:
                                                  gridCrossAxisCount,
                                              mainAxisSpacing: 14,
                                              crossAxisSpacing: 14,
                                              childAspectRatio:
                                                  gridChildAspectRatio,
                                            ),
                                        itemCount: top.length + 1,
                                        itemBuilder: (context, index) {
                                          if (index == 0) {
                                            return _MenuTile(
                                              label: 'Approvals',
                                              color: AppColors.primaryBlue,
                                              icon: Icons.fact_check_rounded,
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        const ApprovalsPage(),
                                                  ),
                                                );
                                              },
                                            );
                                          }
                                          final leaf = top[index - 1];
                                          final color = _tileColor(index - 1);
                                          final icon = _iconFor(leaf);
                                          return _MenuTile(
                                            label: leaf.menuName,
                                            color: color,
                                            icon: icon,
                                            onTap: () => _open(leaf),
                                          );
                                        },
                                      )),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerMenuGroup {
  final String title;
  final IconData icon;
  final List<_CustomerMenuItem> items;

  const _CustomerMenuGroup({
    required this.title,
    required this.icon,
    required this.items,
  });
}

class _CustomerMenuItem {
  final String title;
  final String controllerName;
  final IconData icon;
  final bool canCreate;

  const _CustomerMenuItem({
    required this.title,
    required this.controllerName,
    required this.icon,
    this.canCreate = false,
  });
}

class _CustomerMenuGroupPage extends StatelessWidget {
  final _CustomerMenuGroup group;
  final String companyName;
  final String branchName;

  const _CustomerMenuGroupPage({
    required this.group,
    required this.companyName,
    required this.branchName,
  });

  Future<void> _open(BuildContext context, _CustomerMenuItem item) async {
    final token = await AppStorage.getToken();
    final companyId = await AppStorage.getCompanyId();
    final branchId = await AppStorage.getBranchId();
    if (!context.mounted) return;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session expired. Please login again.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MenuPage(
          title: item.title,
          controllerName: item.controllerName,
          companyId: companyId ?? 0,
          menuId: null,
          canCreate: item.canCreate,
          canRead: true,
          canUpdate: false,
          canDelete: false,
          token: token,
          branchId: branchId,
        ),
      ),
    );
  }

  Color _tileColor(int index) {
    const palette = <Color>[
      Color(0xFF0F766E),
      Color(0xFF2563EB),
      Color(0xFFD97706),
      Color(0xFFE85D75),
      Color(0xFF64748B),
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridCrossAxisCount = screenWidth < 380 ? 2 : 3;

    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: AppColors.cardBackground,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFF2563EB),
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        title: Text(group.title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                companyName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (branchName.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  branchName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ],
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 18),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCrossAxisCount,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: group.items.length,
                  itemBuilder: (context, index) {
                    final item = group.items[index];
                    return _MenuTile(
                      label: item.title,
                      color: _tileColor(index),
                      icon: item.icon,
                      onTap: () => _open(context, item),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuGroupPage extends StatelessWidget {
  final String title;
  final String companyName;
  final String branchName;
  final List<MenuLeaf> items;
  final String token;
  final int? companyId;
  final int? branchId;

  const _MenuGroupPage({
    required this.title,
    required this.companyName,
    required this.branchName,
    required this.items,
    required this.token,
    required this.companyId,
    required this.branchId,
  });

  IconData _iconFor(MenuLeaf leaf) {
    final n = leaf.menuName.toLowerCase();
    final c = leaf.controllerName.toLowerCase();
    if (n.contains('calendar') || c.contains('calendar')) {
      return Icons.calendar_month_rounded;
    }
    if (n.contains('project') || c.contains('project')) {
      return Icons.apartment_rounded;
    }
    if (n.contains('note') || c.contains('note')) {
      return Icons.sticky_note_2_rounded;
    }
    if (n.contains('contact') || c.contains('contact')) {
      return Icons.perm_contact_calendar_rounded;
    }
    if (n.contains('attendance') || c.contains('attendance')) {
      return Icons.fact_check_rounded;
    }
    if (n.contains('help') || c.contains('helpdesk')) {
      return Icons.support_agent_rounded;
    }
    if (n.contains('real') || c.contains('real')) {
      return Icons.home_work_rounded;
    }
    if (n.contains('message') || c.contains('message')) {
      return Icons.chat_bubble_rounded;
    }
    if (n.contains('portal') || c.contains('portal')) return Icons.apps_rounded;
    if (n.contains('time') || c.contains('time')) {
      return Icons.timelapse_rounded;
    }
    return Icons.grid_view_rounded;
  }

  Color _tileColor(int index) {
    const palette = <Color>[
      Color(0xFFE85D75),
      Color(0xFFF3B23E),
      Color(0xFF34D399),
      Color(0xFFFB923C),
      Color(0xFF64748B),
      Color(0xFF14B8A6),
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridCrossAxisCount = screenWidth < 380 ? 3 : 4;
    final gridChildAspectRatio = screenWidth < 380 ? 0.74 : 0.82;

    return Scaffold(
      backgroundColor: const Color(0xFF3A7EA1),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.cardBackground,
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.cardBackground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: kSpaceSM),
              if (branchName.trim().isNotEmpty)
                Text(
                  branchName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.cardBackground.withValues(alpha: 0.85),
                  ),
                ),
              const SizedBox(height: kSpaceLG),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 20),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCrossAxisCount,
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 18,
                    childAspectRatio: gridChildAspectRatio,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final leaf = items[index];
                    final icon = _iconFor(leaf);
                    final color = _tileColor(index);
                    return _MenuTile(
                      label: leaf.menuName,
                      color: color,
                      icon: icon,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MenuPage(
                              title: leaf.menuName,
                              controllerName: leaf.controllerName,
                              companyId: companyId ?? 0,
                              menuId: leaf.id,
                              canCreate: true,
                              canRead: true,
                              canUpdate: true,
                              canDelete: true,
                              token: token,
                              branchId: branchId,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuTile({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.cardBackground;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.75)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icon, color: AppColors.cardBackground, size: 22),
            ),
            const Spacer(),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: const [
                Text(
                  'Open',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.mutedText,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMenuState extends StatelessWidget {
  final VoidCallback onOpenDashboard;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenStakeholder;
  const _EmptyMenuState({
    required this.onOpenDashboard,
    required this.onOpenApprovals,
    required this.onOpenStakeholder,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'No modules assigned',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Ask your administrator to assign menus.\nCore actions are still available.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedText, height: 1.25),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onOpenDashboard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.cardBackground,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.dashboard_rounded),
                label: const Text('Finance Dashboard'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 46,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onOpenApprovals,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.successGreen,
                  foregroundColor: AppColors.cardBackground,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.fact_check_rounded),
                label: const Text('Approvals'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 46,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onOpenStakeholder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.cardBackground,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.assignment_rounded),
                label: const Text('Stakeholder Registration'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
