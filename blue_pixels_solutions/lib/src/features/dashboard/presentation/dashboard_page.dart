import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../auth/presentation/login_page.dart';
import '../../../core/config/app_config.dart';
import '../../../core/storage/app_storage.dart';

class DashboardPage extends StatefulWidget {
  final String companyName;
  final String branchName;

  const DashboardPage({
    super.key,
    required this.companyName,
    required this.branchName,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _bottomNavIndex = 0;
  final Set<String> _expandedMenuIds = {'configurations'};
  String? _userName;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final name = await AppStorage.getUserName();
    final email = await AppStorage.getUserEmail();
    if (!mounted) return;
    setState(() {
      _userName = name;
      _userEmail = email;
    });
  }

  Future<void> _logout() async {
    await AppStorage.clearToken();
    await AppStorage.clearCompanyId();
    await AppStorage.clearCompanyName();
    await AppStorage.clearBranch();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginPage(tenantId: AppConfig.tenantId),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        titleSpacing: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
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
                        errorBuilder: (context, error, stack) =>
                            const Icon(Icons.apartment, size: 18, color: Colors.teal),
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
      ),
      drawer: _DashboardDrawer(
        companyName: widget.companyName,
        branchName: widget.branchName,
        userName: _userName,
        userEmail: _userEmail,
        expandedIds: _expandedMenuIds,
        onToggleExpand: (id) {
          setState(() {
            if (_expandedMenuIds.contains(id)) {
              _expandedMenuIds.remove(id);
            } else {
              _expandedMenuIds.add(id);
            }
          });
        },
      ),
      backgroundColor: const Color(0xFFF3F4FB),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    if (_bottomNavIndex == 1) {
      return const Center(child: Text('Reports', style: TextStyle(fontSize: 18)));
    }
    if (_bottomNavIndex == 2) {
      return const Center(child: Text('Activity', style: TextStyle(fontSize: 18)));
    }
    if (_bottomNavIndex == 3) {
      return _ProfileView(
        userName: _userName,
        userEmail: _userEmail,
        onLogout: _logout,
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeHeader(),
          const SizedBox(height: 20),
          _buildSummaryGrid(),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Rent collection overview'),
          const SizedBox(height: 12),
          const _DonutChartCard(),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Monthly rent trend'),
          const SizedBox(height: 12),
          const _LineChartCard(),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Occupancy by building'),
          const SizedBox(height: 12),
          const _BarChartCard(),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Recent activity'),
          const SizedBox(height: 8),
          const _ActivityList(),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, ${widget.companyName}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.branchName,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return Column(
      children: [
        Row(
          children: const [
            Expanded(
              child: _SummaryCard(
                title: 'Units',
                value: '245',
                subtitle: 'Total units',
                color: Color(0xFF6366F1),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Occupancy',
                value: '89%',
                subtitle: 'Currently occupied',
                color: Color(0xFF22C55E),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(
              child: _SummaryCard(
                title: 'Rent Due',
                value: '\$45k',
                subtitle: 'This month',
                color: Color(0xFFF97316),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Tickets',
                value: '12',
                subtitle: 'Open requests',
                color: Color(0xFFEC4899),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.dashboard_rounded,
                label: 'Dashboard',
                selected: _bottomNavIndex == 0,
                onTap: () => setState(() => _bottomNavIndex = 0),
              ),
              _NavItem(
                icon: Icons.bar_chart_rounded,
                label: 'Reports',
                selected: _bottomNavIndex == 1,
                onTap: () => setState(() => _bottomNavIndex = 1),
              ),
              _NavItem(
                icon: Icons.history_rounded,
                label: 'Activity',
                selected: _bottomNavIndex == 2,
                onTap: () => setState(() => _bottomNavIndex = 2),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                selected: _bottomNavIndex == 3,
                onTap: () => setState(() => _bottomNavIndex = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: selected ? const Color(0xFF2196F3) : const Color(0xFF9CA3AF),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? const Color(0xFF2196F3) : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardDrawer extends StatelessWidget {
  final String companyName;
  final String branchName;
  final String? userName;
  final String? userEmail;
  final Set<String> expandedIds;
  final ValueChanged<String> onToggleExpand;

  const _DashboardDrawer({
    required this.companyName,
    required this.branchName,
    required this.userName,
    required this.userEmail,
    required this.expandedIds,
    required this.onToggleExpand,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _DrawerProfileHeader(
            companyName: companyName,
            branchName: branchName,
            userName: userName,
            userEmail: userEmail,
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 6),
                  child: Text(
                    '— Main',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Setups', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'CRM', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Customer-Admin', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Sale', onTap: () => Navigator.pop(context)),
                _DrawerExpandable(
                  id: 'configurations',
                  icon: Icons.grid_view_rounded,
                  label: 'Configurations',
                  expanded: expandedIds.contains('configurations'),
                  onToggle: () => onToggleExpand('configurations'),
                  children: const [
                    _DrawerSubItem(label: 'Branch', hasArrow: true),
                    _DrawerSubItem(label: 'Branch Users', hasArrow: false),
                    _DrawerSubItem(label: 'Voucher Type', hasArrow: false),
                    _DrawerSubItem(label: 'Voucher Series', hasArrow: false),
                    _DrawerSubItem(label: 'Currency', hasArrow: false),
                    _DrawerSubItem(label: 'Currency Exchange Rate', hasArrow: false),
                    _DrawerSubItem(label: 'Cost Center Dimension', hasArrow: false),
                  ],
                ),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Workflow Engine', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Customers', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Vendors', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Form Fields', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Finance', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Communication', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'Lease', onTap: () => Navigator.pop(context)),
                _DrawerTile(icon: Icons.grid_view_rounded, label: 'HRMS', onTap: () => Navigator.pop(context)),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerProfileHeader extends StatelessWidget {
  final String companyName;
  final String branchName;
  final String? userName;
  final String? userEmail;

  const _DrawerProfileHeader({
    required this.companyName,
    required this.branchName,
    required this.userName,
    required this.userEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      color: Colors.white,
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: const Color(0xFFE5E7EB),
            child: Icon(Icons.person, size: 40, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          Text(
            (userName == null || userName!.trim().isEmpty) ? 'User' : userName!.trim(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
          ),
          if (userEmail != null && userEmail!.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              userEmail!.trim(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF6B7280),
                  ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.description_outlined, size: 22, color: Color(0xFF6B7280))),
              IconButton(onPressed: () {}, icon: const Icon(Icons.mail_outline, size: 22, color: Color(0xFF6B7280))),
              IconButton(onPressed: () {}, icon: const Icon(Icons.person_outline, size: 22, color: Color(0xFF6B7280))),
              IconButton(onPressed: () {}, icon: const Icon(Icons.chat_bubble_outline, size: 22, color: Color(0xFF6B7280))),
              IconButton(onPressed: () {}, icon: const Icon(Icons.power_settings_new, size: 22, color: Color(0xFF6B7280))),
            ],
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20, color: const Color(0xFF6B7280)),
      title: Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF374151))),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Color(0xFF9CA3AF)),
      onTap: onTap,
    );
  }
}

class _DrawerExpandable extends StatelessWidget {
  final String id;
  final IconData icon;
  final String label;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  const _DrawerExpandable({
    required this.id,
    required this.icon,
    required this.label,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: Icon(icon, size: 20, color: expanded ? const Color(0xFF2196F3) : const Color(0xFF6B7280)),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: expanded ? const Color(0xFF2196F3) : const Color(0xFF374151),
            ),
          ),
          trailing: Icon(
            expanded ? Icons.keyboard_arrow_down : Icons.chevron_right,
            size: 22,
            color: expanded ? const Color(0xFF2196F3) : const Color(0xFF9CA3AF),
          ),
          tileColor: expanded ? const Color(0xFFEFF6FF) : null,
          onTap: onToggle,
        ),
        if (expanded) ...children,
      ],
    );
  }
}

class _DrawerSubItem extends StatelessWidget {
  final String label;
  final bool hasArrow;

  const _DrawerSubItem({required this.label, this.hasArrow = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 52, right: 16, top: 2, bottom: 2),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Text('–', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14)),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: hasArrow ? const Color(0xFF2196F3) : const Color(0xFF374151),
          ),
        ),
        trailing: hasArrow ? const Icon(Icons.chevron_right, size: 18, color: Color(0xFF2196F3)) : null,
        onTap: () => Navigator.pop(context),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF9CA3AF),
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
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
    );
  }
}

class _DonutChartCard extends StatelessWidget {
  const _DonutChartCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 52,
                sectionsSpace: 4,
                sections: [
                  PieChartSectionData(
                    value: 65,
                    color: const Color(0xFF22C55E),
                    title: 'Paid',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  PieChartSectionData(
                    value: 20,
                    color: const Color(0xFFF97316),
                    title: 'Due',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  PieChartSectionData(
                    value: 15,
                    color: const Color(0xFFEF4444),
                    title: 'Overdue',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              _LegendDot(color: Color(0xFF22C55E), label: 'Paid'),
              _LegendDot(color: Color(0xFFF97316), label: 'Due'),
              _LegendDot(color: Color(0xFFEF4444), label: 'Overdue'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineChartCard extends StatelessWidget {
  const _LineChartCard();

  @override
  Widget build(BuildContext context) {
    final spots = [
      const FlSpot(0, 3.2),
      const FlSpot(1, 3.8),
      const FlSpot(2, 4.1),
      const FlSpot(3, 3.5),
      const FlSpot(4, 4.6),
      const FlSpot(5, 5.2),
      const FlSpot(6, 4.9),
    ];
    final lineChartData = LineChartData(
      minX: 0,
      maxX: 6,
      minY: 0,
      maxY: 6,
      gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (v) => FlLine(color: Colors.grey.shade200, strokeWidth: 1)),
      titlesData: FlTitlesData(
        show: true,
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            getTitlesWidget: (double value, TitleMeta meta) => Text('${value.toInt()}k', style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF))),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (double value, TitleMeta meta) {
              const labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];
              final i = value.toInt();
              if (i >= 0 && i < labels.length) return Text(labels[i], style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)));
              return const SizedBox();
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: const Color(0xFF2196F3),
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(show: true, color: const Color(0xFF2196F3).withValues(alpha: 0.15)),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SizedBox(
        height: 180,
        child: LineChart(lineChartData),
      ),
    );
  }
}

class _BarChartCard extends StatelessWidget {
  const _BarChartCard();

  @override
  Widget build(BuildContext context) {
    final barGroups = [
      BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 75, color: const Color(0xFF6366F1), width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))], showingTooltipIndicators: [0]),
      BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 88, color: const Color(0xFF22C55E), width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))], showingTooltipIndicators: [0]),
      BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 62, color: const Color(0xFFF97316), width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))], showingTooltipIndicators: [0]),
      BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 91, color: const Color(0xFF2196F3), width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))], showingTooltipIndicators: [0]),
    ];
    final barChartData = BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: 100,
      minY: 0,
      barTouchData: BarTouchData(enabled: false),
      gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (v) => FlLine(color: Colors.grey.shade200, strokeWidth: 1)),
      titlesData: FlTitlesData(
        show: true,
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (double value, TitleMeta meta) => Text('${value.toInt()}%', style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF))),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (double value, TitleMeta meta) {
              const labels = ['A', 'B', 'C', 'D'];
              final i = value.toInt();
              if (i >= 0 && i < labels.length) return Text(labels[i], style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)));
              return const SizedBox();
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      barGroups: barGroups,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SizedBox(
        height: 200,
        child: BarChart(barChartData),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF6B7280),
              ),
        ),
      ],
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList();

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Invoice #1043 paid', 'Apartment 305 • \$1,200'),
      ('New ticket created', 'Leaking sink • Building B'),
      ('Lease renewed', 'Unit 12A • 12 months'),
    ];

    return Column(
      children: items
          .map(
            (e) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF4F46E5),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.$1,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF111827),
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          e.$2,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF6B7280),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  final String? userName;
  final String? userEmail;
  final Future<void> Function() onLogout;

  const _ProfileView({
    required this.userName,
    required this.userEmail,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF3F4FB),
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
                    color: const Color(0xFF111827),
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
                        colors: [Color(0xFFFFEDD5), Color(0xFFFFFBEB)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const CircleAvatar(
                      radius: 44,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person_rounded,
                        size: 42,
                        color: Color(0xFFFB923C),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    (userName == null || userName!.trim().isEmpty) ? 'User' : userName!.trim(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (userEmail == null || userEmail!.trim().isEmpty) ? '' : userEmail!.trim(),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      foregroundColor: const Color(0xFF2563EB),
                      textStyle: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    child: const Text('Edit Profile'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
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
            const _ProfileMenuItem(icon: Icons.person_outline, label: 'Edit Profile'),
            const _ProfileMenuItem(icon: Icons.lock_outline, label: 'Change Password'),
            const _ProfileMenuItem(icon: Icons.notifications_none_rounded, label: 'Notifications'),
            const SizedBox(height: 12),
            const _ProfileSectionHeader(title: 'BUSINESS'),
            const _ProfileMenuItem(icon: Icons.apartment_rounded, label: 'My Properties'),
            const _ProfileMenuItem(icon: Icons.bookmark_border_rounded, label: 'Saved Properties'),
            const _ProfileMenuItem(icon: Icons.insert_chart_outlined_rounded, label: 'Reports'),
            const SizedBox(height: 12),
            const _ProfileSectionHeader(title: 'SUPPORT'),
            const _ProfileMenuItem(icon: Icons.help_outline_rounded, label: 'Help Center'),
            const _ProfileMenuItem(icon: Icons.support_agent_rounded, label: 'Contact Support'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                await onLogout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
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
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF6B7280),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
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
          color: Color(0xFF9CA3AF),
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProfileMenuItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFFFB923C), size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF111827),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF), size: 20),
      onTap: () {},
    );
  }
}
