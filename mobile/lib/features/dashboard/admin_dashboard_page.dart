import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/audit_record.dart';
import '../../services/supabase_service.dart';
import '../../services/repeat_offender_service.dart';
import '../../core/law/law_config_service.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/custom_button.dart';
import '../../routing/app_router.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<AuditRecord> _allAudits = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    final audits = await SupabaseService().fetchAuditHistory();
    if (mounted) {
      setState(() {
        _allAudits = audits;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Admin & Controller Console'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryNavy,
          indicatorColor: AppColors.primaryNavy,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Overview & KPIs'),
            Tab(text: 'Repeat Offenders'),
            Tab(text: 'Audit Triage'),
            Tab(text: 'Law Config v7'),
          ],
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryNavy))
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(),
                  _buildRepeatOffendersTab(),
                  _buildAuditTriageTab(),
                  _buildLawConfigTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    final total = _allAudits.length;
    final passed = _allAudits.where((a) => a.overallVerdict == AuditVerdict.compliant).length;
    final failed = _allAudits.where((a) => a.overallVerdict == AuditVerdict.nonCompliant).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STATEWIDE ENFORCEMENT OVERVIEW',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryNavy, letterSpacing: 0.6),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _buildMetricCard('Total Audits', total.toString(), AppColors.primaryNavy)),
              const SizedBox(width: 10),
              Expanded(child: _buildMetricCard('Compliant (PASS)', passed.toString(), AppColors.passGreen)),
              const SizedBox(width: 10),
              Expanded(child: _buildMetricCard('Non-Compliant', failed.toString(), AppColors.failRed)),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'QUICK AUDIT DISPATCH MODES',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
                ),
                const SizedBox(height: 12),
                InstitutionalButton(
                  label: 'IMAGE MODE (E-COMMERCE & URL REVIEW)',
                  icon: Icons.language_outlined,
                  width: double.infinity,
                  variant: ButtonVariant.outlined,
                  onPressed: () => Navigator.of(context).pushNamed(AppRouter.imageMode),
                ),
                const SizedBox(height: 10),
                InstitutionalButton(
                  label: 'LABEL MODE (PRE-PRESS PROOF AUDIT)',
                  icon: Icons.description_outlined,
                  width: double.infinity,
                  variant: ButtonVariant.outlined,
                  onPressed: () => Navigator.of(context).pushNamed(AppRouter.labelMode),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepeatOffendersTab() {
    final tataDossier = RepeatOffenderService().buildEntityDossier(
      entityName: 'Tata Consumer Products Limited',
      historicalAudits: _allAudits,
    );

    final nestleDossier = RepeatOffenderService().buildEntityDossier(
      entityName: 'Maggi',
      historicalAudits: _allAudits,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'RECIDIVISM & REPEAT OFFENDER INTELLIGENCE',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryNavy, letterSpacing: 0.6),
        ),
        const SizedBox(height: 6),
        const Text(
          'Aggregated from permanent tamper-evident audit records across state and district jurisdictions.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        _buildDossierCard(tataDossier),
        const SizedBox(height: 12),
        _buildDossierCard(nestleDossier),
      ],
    );
  }

  Widget _buildDossierCard(RepeatOffenderDossier dossier) {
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
              Expanded(
                child: Text(
                  dossier.entityName,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: dossier.riskLevel == RecidivismRiskLevel.clean ? AppColors.passContainer : AppColors.failContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  dossier.riskLevel.displayLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: dossier.riskLevel == RecidivismRiskLevel.clean ? AppColors.passText : AppColors.failText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Audits: ${dossier.totalAudits} | Violations: ${dossier.violationCount} | Clean: ${dossier.cleanCount}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Compounding Guidance: ${dossier.recommendedCompoundingBand}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryNavy),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditTriageTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _allAudits.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final audit = _allAudits[idx];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(audit.auditNumber, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryNavy)),
                    Text(audit.productName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    Text(audit.createdFrom.displayLabel, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.fromVerdict(audit.overallVerdict),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLawConfigTab() {
    final config = LawConfigService().exportConfigMetadata();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'REMOTE LAW CONFIGURATION v7.0',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryNavy, letterSpacing: 0.6),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: config.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 150, child: Text(e.key, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary))),
                    Expanded(child: Text(e.value.toString(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
