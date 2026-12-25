import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/motion.dart';
import '../../services/supabase_service.dart';
import '../../routing/app_router.dart';

/// Official Officer Sign In — SEVA polish sprint:
/// staggered entrance, breathing shield, error shake, press-scale button.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscure = true;

  late final AnimationController _breath;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Enter your official email and password.');
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await SupabaseService().signIn(
        email: email,
        password: password,
      );

      if (mounted) {
        HapticFeedback.mediumImpact();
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

  Future<void> _handleDemoLogin() async {
    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await SupabaseService().signInDemo();
      if (mounted) {
        HapticFeedback.mediumImpact();
        Navigator.of(context).pushReplacementNamed(AppRouter.home);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Demo login failed. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: ShakeOnError(
            error: _errorMessage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 28),
                // Institutional badge (breathing shield)
                StaggeredEntrance(
                  index: 0,
                  child: ScaleTransition(
                    scale: Tween(begin: 1.0, end: 1.06)
                        .animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut)),
                    child: Image.asset(
                      'assets/logo/app_logo.png',
                      width: 62,
                      height: 62,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const StaggeredEntrance(
                  index: 1,
                  child: Text(
                    'GOVERNMENT OF INDIA',
                    style: TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const StaggeredEntrance(
                  index: 2,
                  child: Text(
                    'Legal Metrology Auditor',
                    style: TextStyle(
                      color: AppColors.primaryNavy,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const StaggeredEntrance(
                  index: 3,
                  child: Text(
                    'Ministry of Consumer Affairs, Food & Public Distribution',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 34),

                // Form card
                StaggeredEntrance(
                  index: 4,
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
                        Row(
                          children: [
                            Container(width: 26, height: 3, color: AppColors.accentGold),
                            const SizedBox(width: 8),
                            const Text(
                              'OFFICIAL OFFICER SIGN IN',
                              style: TextStyle(
                                color: AppColors.primaryNavy,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Official Email (e.g. .gov.in / .nic.in)',
                            hintText: 'officer@gov.in',
                            prefixIcon: Icon(Icons.badge_outlined, size: 20),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Security Password',
                            prefixIcon: const Icon(Icons.lock_outline, size: 20),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                size: 20,
                                color: AppColors.textTertiary,
                              ),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: Motion.normal,
                          curve: Motion.settle,
                          alignment: Alignment.topCenter,
                          child: _errorMessage == null
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Row(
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
                                ),
                        ),
                        const SizedBox(height: 20),
                        InstitutionalButton(
                          label: 'OFFICIAL SIGN IN',
                          width: double.infinity,
                          isLoading: _isLoading,
                          onPressed: _handleLogin,
                        ),
                        const SizedBox(height: 10),
                        InstitutionalButton(
                          label: 'USE DEMO INSPECTOR ACCOUNT',
                          width: double.infinity,
                          variant: ButtonVariant.outlined,
                          isLoading: _isLoading,
                          onPressed: _handleDemoLogin,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Demo officer: Inspector R. K. Sharma\nID: DL-LM-2026-440 • New Delhi, Delhi',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                StaggeredEntrance(
                  index: 5,
                  child: Center(
                    child: PressScale(
                      onTap: () => Navigator.of(context).pushNamed(AppRouter.register),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Text(
                          'New Field Officer? Register as Inspector of Legal Metrology',
                          style: TextStyle(
                            color: AppColors.primaryNavy,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
