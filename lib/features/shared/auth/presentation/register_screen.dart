import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/user_role.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/primary_button.dart';
import 'auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final UserRole initialRole;

  const RegisterScreen({
    super.key,
    this.initialRole = UserRole.customer,
  });

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  late UserRole _selectedRole;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _otpSent = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).sendOtp(
        phone: _phoneController.text.trim(),
        role: _selectedRole,
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _otpSent = true;
      });
      ToastService.showSuccess(
        context,
        'OTP sent to +91 ${_phoneController.text.trim()}. (Use 123456 for demo)',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastService.showError(context, e.toString());
    }
  }

  Future<void> _handleCompleteRegistration() async {
    if (_otpController.text.trim().length != 6) {
      ToastService.showError(context, 'Please enter a valid 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authControllerProvider.notifier).register(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        role: _selectedRole,
        otp: _otpController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastService.showSuccess(context, 'Account created successfully!');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      String errorMessage = 'Registration failed';
      if (e is ApiException) {
        errorMessage = e.message;
      } else if (e is Exception) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      ToastService.showError(context, errorMessage);
    }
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
                Text(
                  isHost ? 'Join as Host Partner' : 'Create Customer Account',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isHost
                      ? 'Earn up to 80% on every rental by hosting your vehicle.'
                      : 'Rent self-drive cars and two-wheelers in minutes.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),

                // Name
                const Text('Full Name', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your full name' : null,
                  decoration: const InputDecoration(
                    hintText: 'John Doe',
                    prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 16),

                // Phone
                const Text('Mobile Number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: !_otpSent,
                  validator: AppValidators.validatePhone,
                  decoration: InputDecoration(
                    hintText: '9876543210',
                    prefixIcon: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      width: 70,
                      child: const Text('+91', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Email (Optional)
                const Text('Email Address (Optional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'john@example.com',
                    prefixIcon: Icon(Icons.mail_outline_rounded, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 16),

                // Password
                const Text('Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  validator: AppValidators.validatePassword,
                  decoration: InputDecoration(
                    hintText: 'Min 8 chars, 1 upper, 1 lower, 1 digit, 1 special',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textSecondary),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),

                if (_otpSent) ...[
                  const SizedBox(height: 20),
                  const Text('Enter 6-Digit OTP', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryOrange)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 8),
                    decoration: const InputDecoration(
                      hintText: '123456',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Demo OTP is 123456', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      GestureDetector(
                        onTap: _handleSendOtp,
                        child: const Text('Resend OTP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryOrange)),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 28),

                PrimaryButton(
                  title: _otpSent ? 'Verify & Create Account' : 'Send Verification OTP',
                  isLoading: _isLoading,
                  onPressed: _otpSent ? _handleCompleteRegistration : _handleSendOtp,
                ),

                const SizedBox(height: 20),

                // Already have account
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already registered? ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: const Text(
                        'Sign In',
                        style: TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.w800, fontSize: 13),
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
