import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../shared/auth/presentation/auth_controller.dart';

class VendorMoreMenuScreen extends ConsumerWidget {
  const VendorMoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Host Account & Settings', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Host Header Card
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.darkNavy,
                    child: Text(
                      user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'H',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Host Partner',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '+91 ${user?.phone ?? '9876543211'}',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'COMMERCIAL HOST (80% NET)',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.successGreen),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // More Options List
            AppCard(
              child: Column(
                children: [
                  _HostMenuTile(
                    icon: Icons.account_balance_rounded,
                    title: 'Settlements & Bank Accounts',
                    subtitle: 'Manage NEFT/IMPS & withdrawal history',
                    onTap: () => context.push(AppRoutes.vendorSettlements),
                  ),
                  const Divider(height: 1),
                  _HostMenuTile(
                    icon: Icons.verified_user_rounded,
                    title: 'Host Verification & KYC',
                    subtitle: 'Aadhaar, PAN & RC documents',
                    onTap: () => context.push(AppRoutes.vendorKyc),
                  ),
                  const Divider(height: 1),
                  _HostMenuTile(
                    icon: Icons.star_rate_rounded,
                    title: 'Customer Reviews & Feedback',
                    subtitle: 'Respond to ratings on your fleet',
                    onTap: () => context.push('/vendor/reviews'),
                  ),
                  const Divider(height: 1),
                  _HostMenuTile(
                    icon: Icons.calculate_rounded,
                    title: 'Host Earnings Calculator',
                    subtitle: 'Estimate returns on adding more vehicles',
                    onTap: () => context.push(AppRoutes.vendorLanding),
                  ),
                  const Divider(height: 1),
                  _HostMenuTile(
                    icon: Icons.support_agent_rounded,
                    title: 'Host Support & Disputes',
                    subtitle: 'Get dedicated partner assistance',
                    onTap: () => context.push('/shared/support'),
                  ),
                  const Divider(height: 1),
                  _HostMenuTile(
                    icon: Icons.description_outlined,
                    title: 'Host Commercial Agreement',
                    subtitle: '80/20 terms, insurance & claims',
                    onTap: () => context.push('/shared/legal'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Logout
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.errorRed,
                side: const BorderSide(color: AppColors.errorRed),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  ToastService.showSuccess(context, 'Signed out from Host account');
                  context.go(AppRoutes.onboarding);
                }
              },
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Log Out from Partner Panel', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HostMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HostMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.softOrange,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryOrange, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.darkNavy)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
