import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../ui/widgets/app_bottom_nav.dart';
import '../../dashboard/presentation/dashboard_page.dart';

class PropertyDetailsPage extends StatefulWidget {
  final String id;
  final String companyName;
  final String branchName;
  const PropertyDetailsPage({
    super.key,
    required this.id,
    this.companyName = 'ESTATESUITE',
    this.branchName = 'Main Branch',
  });

  @override
  State<PropertyDetailsPage> createState() => _PropertyDetailsPageState();
}

class _PropertyDetailsPageState extends State<PropertyDetailsPage> {
  static const _bg = AppColors.surfaceWhite;
  static const _primary = AppColors.primaryBlue;
  static const _primaryDark = AppColors.primaryDark;
  static const _cardBorder = AppColors.borderSubtle;

  final PageController _heroController = PageController(viewportFraction: 1);
  int _heroIndex = 0;
  bool _animateIn = false;
  String _selectedAvailability = 'For Rent';
  int _bottomNavIndex = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _animateIn = true);
    });
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final propertyName = _nameFromId(widget.id);
    final heroImages = _heroImagesFromId(widget.id);
    final statuses = [
      ('Type', 'Residential'),
      ('Status', _selectedAvailability),
      ('Yield', '8.4%'),
    ];

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 390,
            pinned: true,
            backgroundColor: _primary,
            foregroundColor: AppColors.cardBackground,
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
            ],
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                final expanded = 390.0;
                final collapsed = kToolbarHeight + MediaQuery.of(context).padding.top;
                final t = ((constraints.maxHeight - collapsed) / (expanded - collapsed)).clamp(0.0, 1.0);

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      controller: _heroController,
                      itemCount: heroImages.length,
                      onPageChanged: (index) => setState(() => _heroIndex = index),
                      itemBuilder: (context, index) {
                        return Image.asset(
                          heroImages[index],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.primaryBlue, AppColors.primaryDark],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const Center(
                              child: Icon(Icons.home_work_rounded, color: AppColors.cardBackground, size: 120),
                            ),
                          ),
                        );
                      },
                    ),
                    Container(color: AppColors.primaryDark.withValues(alpha: 0.28 - (t * 0.08))),
                    if (t > 0.60)
                      Positioned(
                        left: 16,
                        right: 16,
                        top: kToolbarHeight + 32,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _glassBadge('Flagship Property'),
                            const SizedBox(height: 8),
                            const Text(
                              'Desert Mirage, Dune District',
                              style: TextStyle(color: AppColors.surfaceWhite, fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                heroImages.length,
                                (index) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  width: _heroIndex == index ? 18 : 7,
                                  height: 7,
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  decoration: BoxDecoration(
                                    color: _heroIndex == index
                                        ? AppColors.cardBackground
                                        : AppColors.cardBackground.withValues(alpha: 0.54),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (t > 0.72)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: AnimatedSlide(
                          duration: const Duration(milliseconds: 420),
                          offset: _animateIn ? Offset.zero : const Offset(0, 0.22),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 420),
                            opacity: _animateIn ? 1 : 0,
                            child: _glassTopStats(statuses),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    propertyName,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Desert Mirage, Dune District',
                    style: TextStyle(fontSize: 13, color: AppColors.mutedText, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  AnimatedSlide(
                    duration: const Duration(milliseconds: 360),
                    offset: _animateIn ? Offset.zero : const Offset(0, 0.08),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 360),
                      opacity: _animateIn ? 1 : 0,
                      child: _kpiRow(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _lifecycleCard(),
                  const SizedBox(height: 16),
                  _propertyOverviewCard(),
                  const SizedBox(height: 16),
                  _floorPlanPreviewCard(),
                  const SizedBox(height: 24),
                  const _SectionHeader(
                    'Documents & Financial Modules',
                    'Manage files, reports, and compliance from one place.',
                  ),
                  const SizedBox(height: 12),
                  _modulesGrid(),
                  const SizedBox(height: 14),
                  _futureViewCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        items: [
          AppBottomNavItemData(
            icon: Icons.dashboard_rounded,
            label: 'Dashboard',
            selected: _bottomNavIndex == 0,
            onTap: () => _openDashboardTab(0),
          ),
          AppBottomNavItemData(
            icon: Icons.home_work_rounded,
            label: 'My Property',
            selected: _bottomNavIndex == 1,
            onTap: () => Navigator.of(context).pop(),
          ),
          AppBottomNavItemData(
            icon: Icons.history_rounded,
            label: 'Activity',
            selected: _bottomNavIndex == 2,
            onTap: () => _openDashboardTab(2),
          ),
          AppBottomNavItemData(
            icon: Icons.person_rounded,
            label: 'Profile',
            selected: _bottomNavIndex == 3,
            onTap: () => _openDashboardTab(3),
          ),
        ],
      ),
    );
  }

  Future<void> _openDashboardTab(int tab) async {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => DashboardPage(
          companyName: widget.companyName,
          branchName: widget.branchName,
          initialBottomNavIndex: tab,
        ),
      ),
      (route) => false,
    );
  }

  Widget _glassBadge(String text) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.cardBackground.withValues(alpha: 0.28)),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.cardBackground),
          ),
        ),
      ),
    );
  }

  Widget _glassTopStats(List<(String, String)> statuses) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withValues(alpha: 0.20),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBackground.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: statuses
                      .map((item) => Expanded(child: _TopStatCell(label: item.$1, value: item.$2)))
                      .toList(),
                ),
              ),
              const SizedBox(width: 8),
              const _AnimatedYieldRing(income: 12450, yieldPercent: 84, size: 72),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kpiRow() {
    return Row(
      children: [
        Expanded(
          child: _InfoCard(
            title: 'Monthly Income',
            value: '\$12,450',
            subtitle: 'Current month',
            icon: Icons.trending_up_rounded,
            accent: _primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoCard(
            title: 'Maintenance',
            value: '\$2,180',
            subtitle: 'Pending bills',
            icon: Icons.build_circle_outlined,
            accent: _primaryDark,
          ),
        ),
      ],
    );
  }

  Widget _lifecycleCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Property Availability',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 2),
          const Text(
            'Set and track current listing lifecycle',
            style: TextStyle(fontSize: 12, color: AppColors.mutedText, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusChip(
                label: 'For Sale',
                selected: _selectedAvailability == 'For Sale',
                onTap: () => setState(() => _selectedAvailability = 'For Sale'),
              ),
              _StatusChip(
                label: 'For Rent',
                selected: _selectedAvailability == 'For Rent',
                onTap: () => setState(() => _selectedAvailability = 'For Rent'),
              ),
              _StatusChip(
                label: 'Rented',
                selected: _selectedAvailability == 'Rented',
                onTap: () => setState(() => _selectedAvailability = 'Rented'),
              ),
              _StatusChip(
                label: 'Lease',
                selected: _selectedAvailability == 'Lease',
                onTap: () => setState(() => _selectedAvailability = 'Lease'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _propertyOverviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            'Property Overview',
            'Key specs and build details',
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 10.0;
              final itemWidth = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  SizedBox(width: itemWidth, child: const _OverviewItem(label: 'Area', value: '4,300 sqft', icon: Icons.square_foot_rounded)),
                  SizedBox(width: itemWidth, child: const _OverviewItem(label: 'Bedrooms', value: '4', icon: Icons.bed_rounded)),
                  SizedBox(width: itemWidth, child: const _OverviewItem(label: 'Bathrooms', value: '3', icon: Icons.bathtub_rounded)),
                  SizedBox(width: itemWidth, child: const _OverviewItem(label: 'Built', value: '2022', icon: Icons.calendar_today_rounded)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _futureViewCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: _primaryDark.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primaryBlue, AppColors.primaryDark]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.view_in_ar_rounded, color: AppColors.cardBackground),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Floor Plan and 360 View', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                SizedBox(height: 2),
                Text(
                  'Future section ready for interactive 3D walkthrough and room-level floor plan.',
                  style: TextStyle(fontSize: 12, color: AppColors.mutedText),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
        ],
      ),
    );
  }

  Widget _floorPlanPreviewCard() {
    final floorPlanImage = _floorPlanFromId(widget.id);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            'Floor Plan Preview',
            'Current unit layout and zoning snapshot',
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                floorPlanImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.surfaceWhite,
                  child: const Center(
                    child: Icon(Icons.maps_home_work_outlined, color: AppColors.mutedText, size: 46),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modulesGrid() {
    const modules = [
      (Icons.description_outlined, 'Property Documents', 'Title deed, NOC, tax records'),
      (Icons.badge_outlined, 'Owner Documents', 'CNIC/Passport, legal authorizations'),
      (Icons.receipt_long_outlined, 'Maintenance Bill', 'Track open and paid maintenance bills'),
      (Icons.request_page_outlined, 'Expense Report', 'Utilities, service charges, repairs'),
      (Icons.insights_outlined, 'Income Report', 'Rent collection and recurring earnings'),
      (Icons.account_balance_outlined, 'Profit & Loss', 'Net cashflow with period filters'),
      (Icons.folder_open_outlined, 'Lease Documents', 'Contracts, renewals, and agreements'),
      (Icons.view_in_ar_rounded, '360 View Ready', 'Future interactive 3D walkthrough'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 920 ? 3 : (width < 380 ? 1 : 2);
        final childAspectRatio = crossAxisCount == 1 ? 2.6 : (crossAxisCount == 2 ? 1.0 : 1.08);

        return GridView.builder(
          itemCount: modules.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final item = modules[index];
            return _ModuleTile(icon: item.$1, title: item.$2, subtitle: item.$3);
          },
        );
      },
    );
  }

  String _nameFromId(String id) {
    switch (id) {
      case 'prop-1':
        return 'Mark Willson Property';
      case 'prop-2':
        return 'Eleanor Pena Property';
      case 'prop-3':
        return 'Bessie Cooper Property';
      case 'prop-4':
        return 'Darrell Steward Property';
      default:
        return 'Property Details';
    }
  }

  List<String> _heroImagesFromId(String id) {
    // Property-specific gallery ordering; can be expanded as unique assets are added.
    switch (id) {
      case 'prop-1':
        return const [
          'assets/images/property_hero.png',
          'assets/images/property_floor_plan.png',
        ];
      case 'prop-2':
        return const [
          'assets/images/property_hero.png',
          'assets/images/property_hero.png',
          'assets/images/property_floor_plan.png',
        ];
      case 'prop-3':
        return const [
          'assets/images/property_floor_plan.png',
          'assets/images/property_hero.png',
        ];
      case 'prop-4':
        return const [
          'assets/images/property_hero.png',
          'assets/images/property_floor_plan.png',
          'assets/images/property_hero.png',
        ];
      default:
        return const [
          'assets/images/property_hero.png',
          'assets/images/property_floor_plan.png',
        ];
    }
  }

  String _floorPlanFromId(String id) {
    return 'assets/images/property_floor_plan.png';
  }
}

class _TopStatCell extends StatelessWidget {
  final String label;
  final String value;
  const _TopStatCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.borderSubtle,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.cardBackground,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
      ),
    );
  }
}

class _AnimatedYieldRing extends StatelessWidget {
  final double income;
  final int yieldPercent;
  final double size;
  const _AnimatedYieldRing({required this.income, required this.yieldPercent, this.size = 78});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: yieldPercent / 100),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: size < 74 ? 6 : 7,
                  backgroundColor: AppColors.cardBackground.withValues(alpha: 0.24),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.surfaceWhite),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${(value * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.cardBackground,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '\$${(income / 1000).toStringAsFixed(1)}k',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.surfaceWhite, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  const _InfoCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.mutedText)),
        ],
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _ModuleRow({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title module will open here')),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primaryBlue, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _OverviewItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryBlue),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.mutedText, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, color: AppColors.primaryDark, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionHeader(this.title, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12.5, color: AppColors.mutedText, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _ModuleTile({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$title module will open here')),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primaryBlue, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppColors.mutedText, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _StatusChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceWhite : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? AppColors.primaryBlue.withValues(alpha: 0.35) : AppColors.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primaryBlue : AppColors.mutedText,
          ),
        ),
      ),
    );
  }
}

