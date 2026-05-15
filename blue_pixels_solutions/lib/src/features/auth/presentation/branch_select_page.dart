import 'package:flutter/material.dart';
import '../../branches/data/branch_api.dart';
import '../../branches/domain/branch_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/storage/app_storage.dart';
import '../../dashboard/presentation/main_menu_page.dart';
import '../../../ui/widgets/app_card.dart';
import '../../../ui/widgets/footer_brand.dart';

class BranchSelectPage extends StatefulWidget {
  final String tenantId;
  final String token;
  final int companyId;
  final String companyName;

  const BranchSelectPage({
    super.key,
    required this.tenantId,
    required this.token,
    required this.companyId,
    required this.companyName,
  });

  @override
  State<BranchSelectPage> createState() => _BranchSelectPageState();
}

class _BranchSelectPageState extends State<BranchSelectPage> {
  List<Branch>? _branches;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchBranches();
  }

  Future<void> _fetchBranches() async {
    setState(() => _loading = true);
    try {
      final api = BranchApi();
      final branches = await api.getByCompanyId(companyId: widget.companyId, token: widget.token);
      setState(() {
        // Only take branches with valid IDs and names as received from the API.
        _branches = branches.where((b) => b.id != 0 && b.name.isNotEmpty).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      body: Column(
        children: [
          // Simplified Top Header Bar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryBlue, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.only(top: 40, bottom: 12, left: 16, right: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.cardBackground,
                  child: ClipOval(
                    child: Container(
                      color: AppColors.cardBackground,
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
                                const Icon(Icons.apartment, size: 18, color: AppColors.primaryBlue),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'ESTATESUITE',
                  style: TextStyle(
                    color: AppColors.cardBackground,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!, style: const TextStyle(color: AppColors.warningAmber)))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: constraints.maxHeight),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Branch Selection',
                                        style: Theme.of(context).textTheme.headlineSmall,
                                      ),
                                      Text(
                                        'Welcome, ${widget.companyName}',
                                        style: Theme.of(context).textTheme.bodyLarge,
                                      ),
                                      const SizedBox(height: kSpaceXL),
                                      if (_branches == null || _branches!.isEmpty)
                                        const Center(child: Text('No branches available.'))
                                      else
                                        Center(
                                          child: Wrap(
                                            spacing: kSpaceLG,
                                            runSpacing: kSpaceLG,
                                            alignment: WrapAlignment.center,
                                            children: _branches!
                                                .map(
                                                  (b) => _BranchCard(
                                                    branch: b,
                                                    onSelect: () async {
                                                      final navigator = Navigator.of(context);
                                                      final companyName = widget.companyName;
                                                      await AppStorage.saveBranch(
                                                        id: b.id,
                                                        name: b.name,
                                                      );
                                                      await AppStorage.saveCustomerPortalSession(true);
                                                      if (!mounted) return;
                                                      navigator.pushReplacement(
                                                        MaterialPageRoute(
                                                          builder: (_) => MainMenuPage(
                                                            companyName: companyName,
                                                            branchName: b.name,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const FooterBrand(),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _BranchCard extends StatelessWidget {
  final Branch branch;
  final VoidCallback onSelect;

  const _BranchCard({required this.branch, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive width. 
        // Max 280, or full width minus padding if smaller than 328 (280+48).
        final cardWidth = constraints.maxWidth < 328 ? constraints.maxWidth : 280.0;
        
        return SizedBox(
          width: cardWidth,
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: kSpaceMD, vertical: 14),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image Container (mimicking the clock in the image)
              Container(
                width: cardWidth - 32, // Adjust image container width
                height: cardWidth - 32, // Keep it square
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: branch.logo != null && branch.logo!.isNotEmpty
                      ? Image.network(
                          branch.logo!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) => Icon(
                            Icons.access_time,
                            size: (cardWidth - 32) * 0.5,
                            color: AppColors.mutedText,
                          ),
                        )
                      : Icon(
                          Icons.access_time,
                          size: (cardWidth - 32) * 0.5,
                          color: AppColors.mutedText,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              // Select Button
              SizedBox(
                width: 100,
                height: 32,
                child: ElevatedButton(
                  onPressed: onSelect,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.cardBackground,
                    padding: EdgeInsets.zero,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Select Branch', style: TextStyle(fontSize: 11)),
                ),
              ),
              const SizedBox(height: 20),
              // Branch Info
              Text(
                branch.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                branch.code,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                branch.address.isEmpty ? 'Address here' : branch.address,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.warningAmber,
                ),
              ),
            ],
            ),
          ),
        );
      },
    );
  }
}
