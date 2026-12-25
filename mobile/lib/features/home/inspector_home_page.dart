import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/profile.dart';
import '../../models/task.dart';
import '../../widgets/three_dot_menu.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/motion.dart';
import '../../services/supabase_service.dart';
import '../../routing/app_router.dart';

class InspectorHomePage extends StatefulWidget {
  const InspectorHomePage({super.key});

  @override
  State<InspectorHomePage> createState() => _InspectorHomePageState();
}

class _InspectorHomePageState extends State<InspectorHomePage> {
  UserProfile? _profile;
  List<InspectionTask> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInspectorData();
  }

  Future<void> _loadInspectorData() async {
    setState(() {
      _isLoading = true;
    });

    _profile = SupabaseService().currentProfile ?? UserProfile.demoInspector();
    final tasks = await SupabaseService().fetchAssignedTasks();

    if (mounted) {
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true, // System back leaves the app normally; no login screen is exposed
      child: Scaffold(
        backgroundColor: AppColors.canvasLight,
        drawer: const AppDrawer(), // slides from LEFT (SEVA UX fix)
        appBar: AppBar(
          automaticallyImplyLeading: false, // no back button on home
          leading: const Padding(
            padding: EdgeInsets.only(left: 12),
            child: Align(alignment: Alignment.centerLeft, child: ThreeDotMenu()),
          ),
          actions: const [],
          title: Row(
            children: [
              Image.asset(
                'assets/logo/app_logo.png',
                width: 30,
                height: 30,
                filterQuality: FilterQuality.high,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LEGAL METROLOGY',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    Text(
                      'Packaging Auditor',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadInspectorData,
            color: AppColors.primaryNavy,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Inspector Identity Header Card
                  _buildInspectorCard(),
                  const SizedBox(height: 24),

                  // Assigned Work / Today Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TODAY',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      if (_tasks.isNotEmpty)
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushNamed(AppRouter.tasks),
                          child: const Text(
                            'View All Tasks',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Empty State vs Active Tasks
                  if (_isLoading) ...[
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: CircularProgressIndicator(color: AppColors.primaryNavy),
                      ),
                    ),
                  ] else if (_tasks.isEmpty) ...[
                    _buildEmptyState(),
                  ] else ...[
                    // Seeded Demo Task Card
                    _buildTaskCard(_tasks.first),
                  ],

                  const SizedBox(height: 24),

                  // ---- FIELD ACTION (hero card + 2-column grid, banking-app pattern) ----
                  const Text(
                    'FIELD ACTION',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // HERO: full-width unscheduled check card (navy gradient)
                  PressScale(
                    onTap: () => Navigator.of(context).pushNamed(AppRouter.unscheduledCheck),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primaryNavy, AppColors.secondaryNavy],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryNavy.withOpacity(0.30),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(Icons.bolt_rounded, color: Color(0xFFFBBF24), size: 24),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'UNSCHEDULED CHECK',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Immediate field audit · market sampling & raids',
                                  style: TextStyle(color: Color(0xFF93C5FD), fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2-col action grid: CONSUMER SCAN + MY TASKS
                  Row(
                    children: [
                      Expanded(
                        child: PressScale(
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRouter.barcodeScanner,
                            arguments: {'is_consumer_scan': true},
                          ),
                          child: _actionTile(
                            icon: Icons.qr_code_scanner_rounded,
                            title: 'CONSUMER SCAN',
                            subtitle: 'Citizen verify',
                            accent: const Color(0xFF15803D),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PressScale(
                          onTap: () => Navigator.of(context).pushNamed(AppRouter.tasks),
                          child: _actionTile(
                            icon: Icons.assignment_turned_in_outlined,
                            title: 'MY TASKS',
                            subtitle: 'View all',
                            accent: AppColors.accentGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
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
              color: accent.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectorCard() {
    final profile = _profile ?? UserProfile.demoInspector();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentGoldLight,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.accentGold, width: 0.8),
                ),
                child: const Text(
                  'OFFICIAL APPOINTMENT',
                  style: TextStyle(
                    color: AppColors.accentGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Text(
                'ID: ${profile.employeeId}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            profile.fullName,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            profile.role.displayTitle.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryNavy,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_city_outlined, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${profile.district}, ${profile.state}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariantLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.done_all,
              color: AppColors.passGreen,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No inspections pending',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "You're all caught up.",
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(InspectionTask task) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                task.taskNumber,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.borderlineBlue, width: 0.8),
                ),
                child: Text(
                  task.priority.label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.borderlineBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            task.product?.productName ?? 'Assigned Commodity',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${task.product != null ? '${task.product!.declaredNetQuantityValue.toStringAsFixed(0)} ${task.product!.declaredNetQuantityUnit} • ' : ''}Routine Compliance Inspection',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.storefront_outlined, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  task.locationName,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: InstitutionalButton(
                  label: 'PRODUCT DETAIL',
                  variant: ButtonVariant.outlined,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.productDetail,
                      arguments: task,
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InstitutionalButton(
                  label: 'START INSPECTION',
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.inspection,
                      arguments: {
                        'task': task,
                        'product': task.product,
                        'created_from': 'ASSIGNED_TASK',
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
