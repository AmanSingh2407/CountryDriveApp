import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/user_role.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final UserRole initialRole;

  const LoginScreen({
    super.key,
    this.initialRole = UserRole.customer,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late UserRole _selectedRole;
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() {
    if (!_formKey.currentState!.validate()) return Future.value();

    setState(() => _isLoading = true);

    return ref.read(authControllerProvider.notifier).login(
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
      expectedRole: _selectedRole,
    ).then((_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastService.showSuccess(
        context,
        'Welcome back to CountryDrive!',
      );
      // Navigation is automatically handled by GoRouter auth redirect based on user role!
    }).catchError((e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      String errorMessage = 'Login failed. Please check your credentials.';
      if (e is ApiException) {
        errorMessage = e.message;
      } else if (e is Exception) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      ToastService.showError(context, errorMessage);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isHost = _selectedRole == UserRole.host;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.darkNavy),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Text(
                  isHost ? 'Host Partner Login' : 'Customer Login',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isHost
                      ? 'Sign in to manage your vehicles, bookings & earnings.'
                      : 'Sign in to explore & book verified cars & bikes.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // Role Selector Pill Tabs
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _RoleTabButton(
                          title: 'Rent a Vehicle',
                          isSelected: !isHost,
                          onTap: () => setState(() => _selectedRole = UserRole.customer),
                        ),
                      ),
                      Expanded(
                        child: _RoleTabButton(
                          title: 'Become Host',
                          isSelected: isHost,
                          onTap: () => setState(() => _selectedRole = UserRole.host),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Phone Field
                const Text(
                  'Phone Number',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.validatePhone,
                  decoration: InputDecoration(
                    hintText: '9876543210',
                    prefixIcon: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      width: 70,
                      child: const Text(
                        '+91',
                        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkNavy),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Password Field
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Password',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy),
                    ),
                    GestureDetector(
                      onTap: () {
                        context.push(AppRoutes.forgotPassword, extra: {'phone': _phoneController.text});
                      },
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textSecondary),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Login Button
                PrimaryButton(
                  title: isHost ? 'Sign In as Host' : 'Sign In as Customer',
                  isLoading: _isLoading,
                  onPressed: _handleLogin,
                ),

                const SizedBox(height: 16),

                // Demo Credentials Helper Card
                AppCard(
                  backgroundColor: AppColors.softOrange.withValues(alpha: 0.5),
                  border: Border.all(color: AppColors.primaryOrange.withValues(alpha: 0.3)),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primaryOrange),
                          SizedBox(width: 6),
                          Text(
                            'Quick Demo Credentials',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isHost
                            ? 'Host: +91 9876543211 / Host@1234'
                            : 'Customer: +91 9876543210 / Customer@1234',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Register Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isHost ? "Don't have a host account? " : "Don't have an account? ",
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    GestureDetector(
                      onTap: () {
                        context.push(AppRoutes.register, extra: {'role': _selectedRole});
                      },
                      child: Text(
                        isHost ? 'Register as Host' : 'Register Now',
                        style: const TextStyle(
                          color: AppColors.primaryOrange,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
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
    );
  }
}

class _RoleTabButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTabButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
