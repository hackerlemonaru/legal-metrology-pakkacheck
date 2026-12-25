import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/audit_record.dart';
import '../../services/supabase_service.dart';
import '../../routing/app_router.dart';

class SavedDraftsPage extends StatefulWidget {
  const SavedDraftsPage({super.key});

  @override
  State<SavedDraftsPage> createState() => _SavedDraftsPageState();
}

class _SavedDraftsPageState extends State<SavedDraftsPage> {
  List<AuditRecord> _drafts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    setState(() => _isLoading = true);
    final list = await SupabaseService().fetchSavedDrafts();
    if (mounted) {
      setState(() {
        _drafts = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Saved Drafts'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDrafts,
          color: AppColors.primaryNavy,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryNavy))
              : _drafts.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.drafts_outlined, size: 40, color: AppColors.textTertiary),
                          SizedBox(height: 12),
                          Text(
                            'No saved drafts',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Unfinished audits will automatically appear here.',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      itemCount: _drafts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final draft = _drafts[index];
                        return _buildDraftItem(draft);
                      },
                    ),
        ),
      ),
    );
  }

  Widget _buildDraftItem(AuditRecord draft) {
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
                draft.auditNumber,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryNavy,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'IN PROGRESS',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.warningText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            draft.productName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRouter.auditReport,
                arguments: draft,
              );
            },
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: const Text('RESUME AUDIT'),
          ),
        ],
      ),
    );
  }
}
