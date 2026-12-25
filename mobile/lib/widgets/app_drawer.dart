import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../routing/app_router.dart';
import '../models/profile.dart';
import '../services/supabase_service.dart';
import 'motion.dart';

/// Government-professional navigation drawer (SEVA polish sprint).
/// Slides from the right via Scaffold.endDrawer; ivory surface,
/// navy profile header, staggered item entrance, press-scale rows.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = SupabaseService().currentProfile ?? UserProfile.demoInspector();
    return Drawer(
      backgroundColor: AppColors.canvasLight,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(18)),
      ),
      width: 308,
      child: Column(
        children: [
          // ---- Profile header (navy) ----
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 22,
              left: 22,
              right: 22,
              bottom: 20,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primaryNavy,
              borderRadius: BorderRadius.only(bottomRight: Radius.circular(18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(Icons.shield_outlined, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.role.displayTitle.toUpperCase(),
                            style: TextStyle(
                              color: AppColors.accentGoldLight,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(height: 2, width: 44, color: AppColors.accentGold),
                const SizedBox(height: 12),
                Text(
                  '${profile.district}, ${profile.state}',
                  style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11.5),
                ),
                Text(
                  'ID: ${profile.employeeId}',
                  style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 10.5),
                ),
              ],
            ),
          ),

          // ---- Nav sections ----
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 14),
              children: [
                _sectionLabel('FIELD WORK'),
                StaggeredEntrance(index: 0, child: _item(context, Icons.assignment_outlined, 'My To-Do Tasks', AppRouter.tasks)),
                StaggeredEntrance(index: 1, child: _item(context, Icons.history_edu_outlined, 'Audit History', AppRouter.history)),
                StaggeredEntrance(index: 2, child: _item(context, Icons.drafts_outlined, 'Saved Drafts', AppRouter.drafts)),
                const _Divider(),
                _sectionLabel('COMPLIANCE CONSOLES'),
                StaggeredEntrance(index: 3, child: _item(context, Icons.language_outlined, 'Image Mode (E-Commerce)', AppRouter.imageMode)),
                StaggeredEntrance(index: 4, child: _item(context, Icons.description_outlined, 'Label Mode (Proof Audit)', AppRouter.labelMode)),
                StaggeredEntrance(index: 5, child: _item(context, Icons.dashboard_outlined, 'Admin & Controller Console', AppRouter.dashboard)),
                const _Divider(),
                _sectionLabel('SYSTEM'),
                StaggeredEntrance(index: 6, child: _item(context, Icons.settings_outlined, 'Settings', AppRouter.settings)),
                StaggeredEntrance(
                  index: 7,
                  child: _action(
                    context,
                    Icons.help_outline,
                    'Help & Audit Guide',
                    () => _showHelpSheet(context),
                  ),
                ),
              ],
            ),
          ),

          // ---- Logout footer ----
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderLight)),
            ),
            padding: EdgeInsets.only(
              left: 22, right: 22, top: 10,
              bottom: MediaQuery.of(context).padding.bottom + 12,
            ),
            child: PressScale(
              onTap: () async {
                final confirmed = await _confirmLogout(context);
                if (confirmed == true) {
                  HapticFeedback.mediumImpact();
                  await SupabaseService().signOut();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.login, (r) => false);
                  }
                }
              },
              child: const Row(
                children: [
                  Icon(Icons.logout_outlined, size: 19, color: AppColors.failRed),
                  SizedBox(width: 12),
                  Text(
                    'Log Out',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.failRed,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String label, String route) {
    return _action(context, icon, label, () => Navigator.of(context).pushNamed(route));
  }

  Widget _action(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return PressScale(
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.of(context).pop();
        Future.microtask(onTap);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
            child: Row(
              children: [
                Icon(icon, size: 19, color: AppColors.secondaryNavy),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmLogout(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Log out of Legal Metrology Auditor?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              const Text(
                'Unlocked audits stay cryptographically sealed in history. Drafts are saved locally.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('STAY SIGNED IN'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.failRed),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('LOG OUT'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          children: const [
            Text(
              'Legal Metrology Audit Guide',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
            ),
            SizedBox(height: 14),
            Text(
              '1. Reference Standard — Always place a ₹10 bimetallic coin (27.00 mm nominal) on a non-essential area of the package.\n\n'
              '2. Minimum Photos — Capture Photo 1 (Back with Barcode) and Photo 2 (Front with Declarations). Side/top faces can be added for small packs.\n\n'
              '3. Measurement Precision — Numeral and letter heights are reported in mm with ±0.30 mm measurement uncertainty.\n\n'
              '4. Language Check — Rule 9(4) requires Hindi (Devanagari) OR English.\n\n'
              '5. Image Mode — Rule 18(2) prohibits selling above pack MRP on e-commerce networks.',
              style: TextStyle(fontSize: 13, height: 1.55, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.symmetric(horizontal: 22, vertical: 10), child: Divider(height: 1, color: AppColors.borderLight));
}
