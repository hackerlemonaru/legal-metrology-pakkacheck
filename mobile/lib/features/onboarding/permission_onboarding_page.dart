import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../services/permission_service.dart';
import '../../routing/app_router.dart';

class PermissionOnboardingPage extends StatefulWidget {
  const PermissionOnboardingPage({super.key});

  @override
  State<PermissionOnboardingPage> createState() => _PermissionOnboardingPageState();
}

class _PermissionOnboardingPageState extends State<PermissionOnboardingPage> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handlePermissionRequest() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final statuses = await PermissionService().requestInspectionPermissions();

    bool hasPermanentlyDenied = false;
    for (final status in statuses.values) {
      if (status == AppPermissionStatus.permanentlyDenied) {
        hasPermanentlyDenied = true;
      }
    }

    setState(() {
      _isLoading = false;
    });

    if (hasPermanentlyDenied) {
      setState(() {
        _errorMessage = 'Required permissions are permanently denied. Please enable Camera and Location in system settings.';
      });
      return;
    }

    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Institutional Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accentGoldLight,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.accentGold, width: 0.8),
                        ),
                        child: const Text(
                          'FIRST LAUNCH SETUP',
                          style: TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'ENABLE INSPECTION ACCESS',
                        style: TextStyle(
                          color: AppColors.primaryNavy,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'To maintain a legally valid and tamper-evident chain of custody, this inspection instrument requires access to verified device sensors.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Permissions List Cards
                      _buildPermissionCard(
                        icon: Icons.camera_alt_outlined,
                        title: 'Camera',
                        description: 'Required for package calibration & ₹10 coin macro evidence capture.',
                      ),
                      const SizedBox(height: 10),
                      _buildPermissionCard(
                        icon: Icons.location_on_outlined,
                        title: 'Foreground Location',
                        description: 'Required for inspection evidence geotagging (GPS coordinates & timestamp).',
                      ),
                      const SizedBox(height: 10),
                      _buildPermissionCard(
                        icon: Icons.notifications_none_outlined,
                        title: 'Notifications',
                        description: 'Required for assigned inspection task updates and background synchronization.',
                      ),

                      if (_errorMessage != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.failContainer,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.failRed),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: AppColors.failRed, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: AppColors.failText, fontSize: 12),
                                ),
                              ),
                              TextButton(
                                onPressed: () => PermissionService().openSettings(),
                                child: const Text('SETTINGS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Primary Action
              InstitutionalButton(
                label: 'CONTINUE',
                width: double.infinity,
                isLoading: _isLoading,
                onPressed: _handlePermissionRequest,
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariantLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: AppColors.primaryNavy, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
