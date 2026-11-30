import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/primary_button.dart';
import 'auth_controller.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  final String? initialPhone;

  const ForgotPasswordScreen({super.key, this.initialPhone});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController;
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _otpSent = false;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.initialPhone ?? '');
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetOtp() async {
    if (_phoneController.text.trim().length < 10) {
      ToastService.showError(context, 'Please enter a valid 10-digit mobile number');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).forgotPassword(
        phone: _phoneController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _otpSent = true;
      });
      ToastService.showSuccess(context, 'Reset code sent. (Use 123456 for demo)');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastService.showError(context, e.toString());
    }
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    if (_otpController.text.trim().length != 6) {
      ToastService.showError(context, 'Please enter a valid 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).resetPassword(
        phone: _phoneController.text.trim(),
        otp: _otpController.text.trim(),
        newPassword: _newPasswordController.text,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastService.showSuccess(context, 'Password reset successful! Please sign in.');
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ToastService.showError(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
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
                const Text(
                  'Reset Password',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter your registered mobile number to receive a verification code.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),

                const Text('Phone Number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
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

                if (_otpSent) ...[
                  const SizedBox(height: 16),
                  const Text('Enter 6-Digit Code', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryOrange)),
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
                  const SizedBox(height: 16),
                  const Text('New Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _newPasswordController,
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
                ],

                const SizedBox(height: 28),

                PrimaryButton(
                  title: _otpSent ? 'Update Password' : 'Send Reset Code',
                  isLoading: _isLoading,
                  onPressed: _otpSent ? _handleResetPassword : _handleSendResetOtp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
