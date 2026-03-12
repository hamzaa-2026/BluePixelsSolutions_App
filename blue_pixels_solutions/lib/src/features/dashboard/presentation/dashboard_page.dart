import 'package:flutter/material.dart';
import '../../auth/domain/login_models.dart';
import 'menu_page.dart';
import '../../auth/data/auth_api.dart';
import '../../branches/data/branch_api.dart';
import '../../branches/domain/branch_models.dart';
import '../../../core/storage/app_storage.dart';
import '../../customer/presentation/customer_welcome_page.dart';
import 'widgets/occupancy_card.dart';
import 'widgets/rent_collection_card.dart';
import 'widgets/maintenance_summary_card.dart';
import 'widgets/activity_feed_card.dart';
import '../../properties/presentation/properties_screen.dart';
import '../../tenants/presentation/tenant_list_page.dart';
import '../../maintenance/presentation/work_order_list_page.dart';
import '../../ui_samples/profile_settings_screen.dart';
import '../../auth/presentation/start_gate.dart';

class DashboardPage extends StatefulWidget {
  final String tenantId;
  final String userName;
  final int companyId;
  final List<GroupMenu> menus;
  final String token;
  final Subscription? subscription;
  const DashboardPage({
    super.key,
    required this.tenantId,
    required this.userName,
    required this.companyId,
    required this.menus,
    required this.token,
    this.subscription,
  });
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late List<GroupMenu> _menus = List.of(widget.menus);
  bool _loadingMenus = false;
  String? _menusError;
  List<Branch> _branches = [];
  bool _loadingBranches = false;
  String? _branchesError;
  int _tabIndex = 0;
  final TextEditingController _menuSearch = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();
  String _fy = 'FY 2025';
  String _month = 'November';
  int? _selectedBranchId;
  String? _selectedBranchName;

  @override
  void initState() {
    super.initState();
    if (_menus.isEmpty) {
      _refreshMenus();
    }
    _fetchBranches();
  }
  @override
  void dispose() {
    _menuSearch.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshMenus() async {
    setState(() {
      _loadingMenus = true;
      _menusError = null;
    });
    try {
      final api = AuthApi(tenantId: widget.tenantId);
      final resp = await api.selectCompany(
        companyId: widget.companyId,
        userName: widget.userName,
        token: widget.token,
      );
      if (mounted) {
        setState(() => _menus = resp.groupedMenusList);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _menusError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _loadingMenus = false);
      }
    }
  }

  Future<void> _fetchBranches() async {
    setState(() {
      _loadingBranches = true;
      _branchesError = null;
    });
    try {
      final api = BranchApi();
      final stored = await AppStorage.getCompanyId();
      final cid = stored ?? widget.companyId;
      final items = await api.getByCompanyId(companyId: cid, token: widget.token);
      if (mounted) {
        setState(() => _branches = items);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _branchesError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _loadingBranches = false);
      }
    }
  }

  // Computes the AppBar title based on current tab index.
  String _titleForIndex() {
    switch (_tabIndex) {
      case 1:
        return 'Properties';
      case 2:
        return 'Tenants';
      case 3:
        return 'Maintenance';
      case 4:
        return 'Profile';
      default:
        return 'Dashboard • Company ${widget.companyId}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex()),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
          IconButton(
            onPressed: _loadingMenus ? null : _refreshMenus,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload menus',
          ),
        ],
      ),
      // Static bottom navigation.
      // IndexedStack preserves each tab state while switching.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) {
          setState(() => _tabIndex = i);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.home_work_outlined), selectedIcon: Icon(Icons.home_work), label: 'Properties'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Tenants'),
          NavigationDestination(icon: Icon(Icons.build_outlined), selectedIcon: Icon(Icons.build), label: 'Maintenance'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4FC3F7), Color(0xFF00BCD4)],
                  ),
                ),
                accountName: Text(widget.userName),
                accountEmail: Text(() {
                  final base = widget.subscription == null
                      ? 'Company ${widget.companyId}'
                      : 'Company ${widget.companyId} • ${widget.subscription!.subscriptionStatus} • Expires ${widget.subscription!.subscriptionExpiry}';
                  if (_selectedBranchName != null) {
                    return '$base • Branch: ${_selectedBranchName!}';
                  }
                  return base;
                }()),
                currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: TextField(
                  controller: _menuSearch,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search menu…',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              if (_loadingMenus)
                const ListTile(
                  leading: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  title: Text('Loading menus...'),
                )
              else if (_menus.isEmpty)
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('No menus available'),
                  subtitle: Text(_menusError ?? 'Tap refresh to try again'),
                  trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshMenus),
                )
              else
                ..._filteredGroups().map((g) {
                  final icon = _groupIcon(g.menuName);
                  final filteredSubs = g.sysSubMenu.where((s) {
                    final q = _menuSearch.text.trim().toLowerCase();
                    if (q.isEmpty) return true;
                    return s.menuName.toLowerCase().contains(q) || s.controllerName.toLowerCase().contains(q);
                  }).toList();
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        leading: Icon(icon),
                        title: Text(g.menuName),
                        childrenPadding: const EdgeInsets.only(left: 12, right: 8, bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        children: filteredSubs.isEmpty
                            ? [const ListTile(title: Text('No entries'))]
                            : filteredSubs
                                .map(
                                  (s) => ListTile(
                                    dense: true,
                                    title: Text(s.menuName),
                                    subtitle: Text('${s.controllerName}${s.isReadAllowed ? '' : ' • no read'}'),
                                    enabled: s.isReadAllowed,
                                    trailing: s.isReadAllowed ? const Icon(Icons.chevron_right) : const Icon(Icons.lock_outline),
                                    onTap: !s.isReadAllowed
                                        ? null
                                        : () {
                                            Navigator.pop(context);
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => MenuPage(
                                                  title: s.menuName,
                                                  controllerName: s.controllerName,
                                                  canCreate: s.isCreateAllowed,
                                                  canRead: s.isReadAllowed,
                                                  canUpdate: s.isUpdateAllowed,
                                                  canDelete: s.isDeleteAllowed,
                                                  token: widget.token,
                                                  branchId: _selectedBranchId,
                                                ),
                                              ),
                                            );
                                          },
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                  );
                }),
              const Divider(),
              const ListTile(leading: Icon(Icons.person_outline), title: Text('Profile')),
              const ListTile(leading: Icon(Icons.settings_outlined), title: Text('Settings')),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () async {
                  Navigator.pop(context);
                  await AppStorage.clearToken();
                  await AppStorage.clearUserName();
                  await AppStorage.clearCompanyId();
                  await AppStorage.clearBranch();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => StartGate(tenantId: widget.tenantId)),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      // State-preserving content host for tab pages.
      body: IndexedStack(
        index: _tabIndex,
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _simpleDashboard(context), // Dashboard landing content
                  ],
                ),
              ),
            ),
          ),
          const PropertiesScreen(),
          const TenantListPage(),
          const WorkOrderListPage(),
          ProfileSettingsScreen(tenantId: widget.tenantId),
        ],
      ),
    );
  }

  Widget _simpleDashboard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hello, ${widget.userName}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(widget.subscription == null ? 'Company ${widget.companyId}' : 'Company ${widget.companyId} • ${widget.subscription!.subscriptionStatus}'),
        const SizedBox(height: 12),
        OccupancyCard(occupiedPct: 92),
        const SizedBox(height: 12),
        RentCollectionCard(collected: 42110, expected: 67000),
        const SizedBox(height: 12),
        MaintenanceSummaryCard(open: 5, inProgress: 3, completed: 12),
        const SizedBox(height: 12),
        ActivityFeedCard(items: const [
          {'title': 'New tenant application', 'time': 'Just now'},
          {'title': 'Maintenance ticket updated', 'time': '5 min ago'},
          {'title': 'Rent payment recorded', 'time': '1 h ago'},
        ]),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_selectedBranchName != null)
                  Chip(
                    label: Text('Branch: ${_selectedBranchName!}'),
                    avatar: const Icon(Icons.apartment, size: 18),
                  ),
                Chip(
                  label: FutureBuilder<int?>(
                    future: AppStorage.getCompanyId(),
                    builder: (context, snap) => Text('Company ID: ${snap.data ?? widget.companyId}'),
                  ),
                  avatar: const Icon(Icons.badge, size: 18),
                ),
                _filterChip(
                  label: _fy,
                  onTap: () async {
                    final selected = await _pickFrom(context, 'Select FY', ['FY 2023', 'FY 2024', 'FY 2025']);
                    if (selected != null) setState(() => _fy = selected);
                  },
                  icon: Icons.date_range,
                ),
                _filterChip(
                  label: _month,
                  onTap: () async {
                    final selected = await _pickFrom(context, 'Select Month', const [
                      'January','February','March','April','May','June','July','August','September','October','November','December'
                    ]);
                    if (selected != null) setState(() => _month = selected);
                  },
                  icon: Icons.event,
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search…',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onSubmitted: (v) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Searching for "$v"')));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Branch Selection'),
                const SizedBox(height: 12),
                if (_loadingBranches)
                  const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
                else if (_branches.isEmpty)
                  SizedBox(
                    height: 140,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_branchesError ?? 'No branches found'),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _fetchBranches,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: _branches.map((b) => _buildBranchCard(context, b)).toList()),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _filterChip({required String label, required VoidCallback onTap, required IconData icon}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.blueGrey),
            const SizedBox(width: 6),
            Text(label),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.blueGrey),
          ],
        ),
      ),
    );
  }

  Future<String?> _pickFrom(BuildContext context, String title, List<String> options) async {
    return showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(title)),
            for (final o in options)
              ListTile(
                title: Text(o),
                onTap: () => Navigator.pop(context, o),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchCard(BuildContext context, Branch b) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      width: 280,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 4))],
                ),
                child: const Icon(Icons.access_time, size: 80, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(b.code, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(b.address.isEmpty ? 'Address here' : b.address, style: const TextStyle(color: Colors.redAccent)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedBranchId = b.id;
                      _selectedBranchName = b.name;
                    });
                    AppStorage.saveBranch(id: b.id, name: b.name);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CustomerWelcomePage(
                          userName: widget.userName,
                          companyId: widget.companyId,
                          branchId: b.id,
                          branchName: b.name,
                        ),
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Branch selected: ${b.name}')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text(_selectedBranchId == b.id ? 'Selected' : 'Select Branch'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

 

 

  List<GroupMenu> _filteredGroups() {
    final q = _menuSearch.text.trim().toLowerCase();
    if (q.isEmpty) return _menus;
    return _menus
        .map((g) {
          final subs = g.sysSubMenu.where((s) => s.menuName.toLowerCase().contains(q) || s.controllerName.toLowerCase().contains(q)).toList();
          if (g.menuName.toLowerCase().contains(q) || subs.isNotEmpty) {
            return GroupMenu(id: g.id, menuName: g.menuName, sysSubMenu: subs);
          }
          return null;
        })
        .whereType<GroupMenu>()
        .toList();
  }

  IconData _groupIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('setup')) return Icons.tune;
    if (n.contains('crm')) return Icons.people_outline;
    if (n.contains('sale')) return Icons.store_mall_directory_outlined;
    if (n.contains('config')) return Icons.settings_suggest_outlined;
    if (n.contains('finance') || n.contains('account')) return Icons.account_balance_wallet_outlined;
    if (n.contains('customer')) return Icons.person_outline;
    if (n.contains('vendor')) return Icons.local_shipping_outlined;
    if (n.contains('workflow')) return Icons.hub_outlined;
    if (n.contains('form')) return Icons.view_list_outlined;
    if (n.contains('lease')) return Icons.business_outlined;
    if (n.contains('hrms')) return Icons.badge_outlined;
    if (n.contains('commun')) return Icons.chat_bubble_outline;
    return Icons.folder_open;
  }
}
