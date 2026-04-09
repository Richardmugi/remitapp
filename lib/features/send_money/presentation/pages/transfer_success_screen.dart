import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/utils/formatters.dart';
import '../bloc/send_money_state.dart';
import '../../domain/entities/transfer_entity.dart';

class TransferSuccessScreen extends StatefulWidget {
  final SendMoneySuccess successState;

  const TransferSuccessScreen({super.key, required this.successState});

  @override
  State<TransferSuccessScreen> createState() => _TransferSuccessScreenState();
}

class _TransferSuccessScreenState extends State<TransferSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkController;
  late AnimationController _confettiController;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(vsync: this, duration: 600.ms)
      ..forward();
    _confettiController = AnimationController(vsync: this, duration: 2000.ms)
      ..repeat(reverse: true);

    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _checkController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.successState;
    final t = s.transfer;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              _buildSuccessIcon(),
              const SizedBox(height: 32),
              Text(
                'Transfer Sent!',
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1),
              const SizedBox(height: 12),
              Text(
                'Your money is on its way to ${t.recipient?.fullName ?? 'recipient'}',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ).animate(delay: 500.ms).fadeIn(),
              const SizedBox(height: 32),
              _buildAmountCard(t),
              const SizedBox(height: 20),
              _buildDetailsCard(s.transactionId, t),
              const Spacer(),
              _buildActions(context, s),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIcon() {
    return Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _confettiController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1 + _confettiController.value * 0.05,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success.withOpacity(
                        0.05 + _confettiController.value * 0.04,
                      ),
                    ),
                  ),
                );
              },
            ),
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.successLight,
              ),
            ),
            AnimatedBuilder(
              animation: _checkController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _checkController.value,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.success.withOpacity(0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                );
              },
            ),
          ],
        )
        .animate(delay: 100.ms)
        .scale(
          begin: const Offset(0.5, 0.5),
          duration: 600.ms,
          curve: Curves.elasticOut,
        );
  }

  Widget _buildAmountCard(TransferEntity t) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You Sent',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
              Text(
                AppFormatters.formatCurrency(t.sendAmount, 'USD'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            color: Colors.white54,
            size: 22,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'They Receive',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
              Text(
                '${t.destinationCountry.currencySymbol}${AppFormatters.formatAmount(t.receiveAmount)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 600.ms).fadeIn().slideY(begin: 0.1);
  }

  Widget _buildDetailsCard(String transactionId, TransferEntity t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _DetailRow(label: 'Transaction ID', value: transactionId),
          _DetailRow(label: 'Recipient', value: t.recipient?.fullName ?? '—'),
          _DetailRow(label: 'Destination', value: t.destinationCountry.name),
          _DetailRow(
            label: 'Delivery',
            value: t.deliveryMethod == 'bank_transfer'
                ? '1–3 business days'
                : 'Within minutes',
          ),
          _DetailRow(label: 'Status', isSuccess: true),
        ],
      ),
    ).animate(delay: 700.ms).fadeIn().slideY(begin: 0.1);
  }

  Widget _buildActions(BuildContext context, SendMoneySuccess s) {
    return Column(
      children: [
        AppGradientButton(
          text: 'Share Receipt',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Receipt shared!'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ).animate(delay: 800.ms).fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 12),
        AppButton(
          text: 'Send Another',
          isOutlined: true,
          onPressed: () => context.go('/send'),
        ).animate(delay: 900.ms).fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go('/home'),
          child: Text(
            'Back to Home',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ).animate(delay: 950.ms).fadeIn(),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String? value;
  final bool isSuccess;
  const _DetailRow({required this.label, this.value, this.isSuccess = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
          if (isSuccess)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Processing',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              value ?? '',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }
}
