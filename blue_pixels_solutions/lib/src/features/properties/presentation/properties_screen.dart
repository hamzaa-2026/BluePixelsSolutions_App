import 'package:flutter/material.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../ui/widgets/app_card.dart';
import '../../../ui/widgets/app_bottom_nav.dart';
import 'property_details_page.dart';

class PropertiesScreen extends StatefulWidget {
  final String companyName;
  final String branchName;

  const PropertiesScreen({
    super.key,
    required this.companyName,
    required this.branchName,
  });

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  int _bottomNavIndex = 1;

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

  @override
  Widget build(BuildContext context) {
    const categories = [
      (Icons.house_rounded, 'House'),
      (Icons.villa_rounded, 'Villa'),
      (Icons.apartment_rounded, 'Apartment'),
      (Icons.holiday_village_rounded, 'Bungalow'),
      (Icons.cabin_rounded, 'Farmhouse'),
    ];

    const recommended = [
      _PropertyCardData('prop-1', 'Mark Willson Property', '\$1900/Month', 'Dr. San Jose, South Dakota'),
      _PropertyCardData('prop-2', 'Eleanor Pena Property', '\$1200/Month', '1901 Thornridge Cir.'),
    ];

    const nearby = [
      _PropertyCardData('prop-3', 'Bessie Cooper Property', '\$1000/Month', '8502 Preston Rd. Inglewood'),
      _PropertyCardData('prop-4', 'Darrell Steward Property', '\$1250/Month', 'Connecticut 35624'),
    ];

    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        foregroundColor: AppColors.cardBackground,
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
          icon: const Icon(Icons.arrow_back, color: AppColors.cardBackground),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'My Property',
          style: TextStyle(
            color: AppColors.cardBackground,
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search, color: AppColors.cardBackground)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.tune_rounded, color: AppColors.cardBackground)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Location', style: TextStyle(fontSize: 13, color: AppColors.mutedText)),
            const SizedBox(height: 4),
            const Row(
              children: [
                Icon(Icons.location_on, size: 18, color: AppColors.primaryDark),
                SizedBox(width: 4),
                Text(
                  'Lahore, Pakistan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.2),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: kSpaceMD, vertical: 10),
                      child: const Row(
                      children: [
                        Icon(Icons.search, color: AppColors.mutedText),
                        SizedBox(width: 8),
                        Text('Search', style: TextStyle(color: AppColors.mutedText, fontSize: 14)),
                      ],
                    ),
                  ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.primaryBlue, AppColors.accent]),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.tune, color: AppColors.cardBackground),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final item = categories[i];
                  return Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderSubtle),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(item.$1, color: AppColors.primaryBlue),
                      ),
                      const SizedBox(height: 6),
                      Text(item.$2, style: const TextStyle(fontSize: 13, color: AppColors.mutedText)),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            const _SectionTitle(title: 'Recommended Property'),
            const SizedBox(height: 10),
            SizedBox(
              height: 250,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recommended.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) => _RecommendedPropertyCard(
                  data: recommended[i],
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PropertyDetailsPage(
                        id: recommended[i].id,
                        companyName: widget.companyName,
                        branchName: widget.branchName,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: kSpaceLG),
            const _SectionTitle(title: 'Nearby Property'),
            const SizedBox(height: 10),
            ...nearby.map(
              (item) => _NearbyPropertyRow(
                data: item,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PropertyDetailsPage(
                      id: item.id,
                      companyName: widget.companyName,
                      branchName: widget.branchName,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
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
            onTap: () => setState(() => _bottomNavIndex = 1),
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
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 30 - 10,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
        const Spacer(),
        const Text(
          'See all',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
        ),
      ],
    );
  }
}

class _RecommendedPropertyCard extends StatelessWidget {
  final _PropertyCardData data;
  final VoidCallback onTap;
  const _RecommendedPropertyCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 190,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.surfaceWhite, AppColors.borderSubtle],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Icon(Icons.home_work_rounded, size: 44, color: AppColors.mutedText),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(color: AppColors.cardBackground, shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_border_rounded, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Home', style: TextStyle(fontSize: 11, color: AppColors.mutedText)),
              const SizedBox(height: 2),
              Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                data.address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
              ),
              const SizedBox(height: 5),
              Text(data.price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyPropertyRow extends StatelessWidget {
  final _PropertyCardData data;
  final VoidCallback onTap;
  const _NearbyPropertyRow({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.07),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 98,
                  height: 74,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.surfaceWhite, AppColors.borderSubtle],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(Icons.home_work_rounded, size: 34, color: AppColors.mutedText),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Home', style: TextStyle(fontSize: 11, color: AppColors.mutedText)),
                    Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(
                      data.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
                    ),
                    const SizedBox(height: 2),
                    Text(data.price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(color: AppColors.cardBackground, shape: BoxShape.circle),
                child: const Icon(Icons.favorite_border_rounded, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PropertyCardData {
  final String id;
  final String title;
  final String price;
  final String address;
  const _PropertyCardData(this.id, this.title, this.price, this.address);
}
