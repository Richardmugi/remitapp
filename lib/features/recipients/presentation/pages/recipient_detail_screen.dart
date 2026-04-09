import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../recipients/domain/entities/recipient_entity.dart';
import '../../../send_money/presentation/bloc/send_money_bloc.dart';
import '../../../send_money/presentation/bloc/send_money_event.dart';

class RecipientDetailScreen extends StatelessWidget {
  final RecipientEntity recipient;
  const RecipientDetailScreen({super.key, required this.recipient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: recipient.fullName, showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildProfileCard(
              context,
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08),
            const SizedBox(height: 16),
            _buildDetailsCard()
                .animate(delay: 100.ms)
                .fadeIn()
                .slideY(begin: 0.08),
            const SizedBox(height: 24),
            AppGradientButton(
              text: 'Send Money',
              onPressed: () {
                context.read<SendMoneyBloc>().add(
                  SendMoneySelectRecipient(recipient: recipient),
                );
                context.push('/review-transfer');
              },
            ).animate(delay: 200.ms).fadeIn(),
            const SizedBox(height: 12),
            AppButton(
              text: 'Edit Recipient',
              isOutlined: true,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Edit coming soon'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ).animate(delay: 250.ms).fadeIn(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                recipient.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            recipient.fullName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            recipient.countryName,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  recipient.deliveryMethod == 'bank_transfer'
                      ? Icons.account_balance_rounded
                      : Icons.phone_android_rounded,
                  color: Colors.white,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  recipient.deliveryMethod == 'bank_transfer'
                      ? 'Bank Transfer'
                      : 'Mobile Money',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Details',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (recipient.email != null)
            _DetailRow(label: 'Email', value: recipient.email!),
          if (recipient.bankName != null)
            _DetailRow(label: 'Bank', value: recipient.bankName!),
          if (recipient.bankAccountNumber != null)
            _DetailRow(
              label: 'Account No.',
              value: _maskAccount(recipient.bankAccountNumber!),
            ),
          if (recipient.bankRoutingNumber != null)
            _DetailRow(label: 'Routing', value: recipient.bankRoutingNumber!),
          if (recipient.mobileMoneyProvider != null)
            _DetailRow(
              label: 'Provider',
              value: recipient.mobileMoneyProvider!,
            ),
          if (recipient.mobileMoneyNumber != null)
            _DetailRow(
              label: 'Mobile No.',
              value: _maskPhone(recipient.mobileMoneyNumber!),
            ),
          _DetailRow(label: 'Added', value: _formatDate(recipient.createdAt)),
        ],
      ),
    );
  }

  String _maskAccount(String acct) {
    if (acct.length <= 4) return '•' * acct.length;
    return '${'•' * (acct.length - 4)}${acct.substring(acct.length - 4)}';
  }

  String _maskPhone(String phone) {
    if (phone.length <= 4) return phone;
    return '${phone.substring(0, 4)}${'•' * (phone.length - 8)}${phone.substring(phone.length - 4)}';
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
