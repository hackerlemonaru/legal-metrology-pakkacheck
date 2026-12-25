import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/motion.dart';
import '../../services/supabase_service.dart';
import '../../routing/app_router.dart';

class RegisterInspectorPage extends StatefulWidget {
  const RegisterInspectorPage({super.key});

  @override
  State<RegisterInspectorPage> createState() => _RegisterInspectorPageState();
}

class _RegisterInspectorPageState extends State<RegisterInspectorPage> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _stateController = TextEditingController(text: 'Delhi');
  final _districtController = TextEditingController(text: 'New Delhi');
  final _passwordController = TextEditingController();

  String _selectedRole = 'INSPECTOR';
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handleRegistration() async {
    if (_fullNameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty ||
        _employeeIdController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please complete all required fields.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await SupabaseService().registerInspector(
        fullName: _fullNameController.text.trim(),
        officialEmail: _emailController.text.trim(),
        password: _passwordController.text,
        mobile: _mobileController.text.trim(),
        employeeId: _employeeIdController.text.trim(),
        state: _stateController.text.trim(),
        district: _districtController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRouter.home);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Inspector Registration'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: ShakeOnError(
            error: _errorMessage,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StaggeredEntrance(
                index: 0,
                child: Row(
                  children: [
                    Container(width: 26, height: 3, color: AppColors.accentGold),
                    const SizedBox(width: 8),
                    const Text(
                      'FIELD OFFICER REGISTRATION',
                      style: TextStyle(
                        color: AppColors.primaryNavy,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const StaggeredEntrance(
                index: 1,
                child: Text(
                  'Public self-registration is strictly restricted to Field Inspectors of Legal Metrology. Controller and Assistant Controller roles are administrative and provisioned via central authority.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Fields Container
              StaggeredEntrance(
                index: 2,
                child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withOpacity(0.05),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(labelText: 'Full Official Name *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Official Email (.gov.in / .nic.in) *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Account Password *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Official Mobile Number *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _employeeIdController,
                      decoration: const InputDecoration(labelText: 'Government Employee / Officer ID *'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _stateController,
                            decoration: const InputDecoration(labelText: 'State / UT *'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _districtController,
                            decoration: const InputDecoration(labelText: 'District *'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Role Selector Section
                    const Text(
                      'DESIGNATED APPOINTMENT ROLE',
                      style: TextStyle(
                        color: AppColors.primaryNavy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Role Option 1: Inspector (Selectable)
                    _buildRoleOption(
                      title: 'Inspector of Legal Metrology',
                      subtitle: 'Field inspection, physical package sampling & evidence logging',
                      isSelected: _selectedRole == 'INSPECTOR',
                      isEnabled: true,
                      onTap: () {
                        setState(() {
                          _selectedRole = 'INSPECTOR';
                        });
                      },
                    ),
                    const SizedBox(height: 8),

                    // Role Option 2: Assistant Controller (Disabled)
                    _buildRoleOption(
                      title: 'Assistant Controller of Legal Metrology',
                      subtitle: 'District task management & audit review (Admin provisioned)',
                      isSelected: false,
                      isEnabled: false,
                      onTap: () {},
                    ),
                    const SizedBox(height: 8),

                    // Role Option 3: Controller (Disabled)
                    _buildRoleOption(
                      title: 'Controller of Legal Metrology',
                      subtitle: 'Statewide jurisdiction & legal enforcement (Admin provisioned)',
                      isSelected: false,
                      isEnabled: false,
                      onTap: () {},
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, size: 15, color: AppColors.failRed),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: AppColors.failRed, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 24),
                    InstitutionalButton(
                      label: 'COMPLETE REGISTRATION',
                      width: double.infinity,
                      isLoading: _isLoading,
                      onPressed: _handleRegistration,
                    ),
                  ],
                ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleOption({
    required String title,
    required String subtitle,
    required bool isSelected,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    final borderColor = isSelected
        ? AppColors.primaryNavy
        : (isEnabled ? AppColors.borderLight : AppColors.borderLight);

    final bgColor = isSelected
        ? const Color(0xFFEFF6FF)
        : (isEnabled ? AppColors.surfaceLight : AppColors.surfaceVariantLight);

    return InkWell(
      onTap: isEnabled
          ? () {
              HapticFeedback.selectionClick();
              onTap();
            }
          : null,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: Motion.normal,
        curve: Motion.settle,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : (isEnabled ? Icons.radio_button_off : Icons.lock_outline),
              size: 18,
              color: isSelected
                  ? AppColors.primaryNavy
                  : (isEnabled ? AppColors.textSecondary : AppColors.textTertiary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isEnabled ? AppColors.textPrimary : AppColors.textTertiary,
                          ),
                        ),
                      ),
                      if (!isEnabled) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.neutralContainer,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: const Text(
                            'LOCKED',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppColors.neutralText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isEnabled ? AppColors.textSecondary : AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
