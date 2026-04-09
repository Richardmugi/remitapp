import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/utils/formatters.dart';
import '../bloc/send_money_bloc.dart';
import '../bloc/send_money_event.dart';
import '../bloc/send_money_state.dart';
import '../../../auth/presentation/widgets/pin_input_widget.dart';

class ReviewTransferScreen extends StatefulWidget {
  const ReviewTransferScreen({super.key});

  @override
  State<ReviewTransferScreen> createState() => _ReviewTransferScreenState();
}

class _ReviewTransferScreenState extends State<ReviewTransferScreen> {
  bool _showPinConfirm = false;
  // ignore: unused_field
  String _pin = '';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SendMoneyBloc, SendMoneyState>(
      listener: (context, state) {
        if (state is SendMoneySuccess) {
          context.go('/transfer-success', extra: state);
        } else if (state is SendMoneyError) {
          setState(() => _showPinConfirm = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final inProgress = state is SendMoneyInProgress ? state : null;
        final isLoading = state is SendMoneyLoading;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: const CustomAppBar(title: 'Review Transfer', showBack: true),
          body: _showPinConfirm
              ? _buildPinConfirmation(context, inProgress, isLoading)
              : _buildReview(context, inProgress),
        );
      },
    );
  }

  Widget _buildReview(BuildContext context, SendMoneyInProgress? state) {
    if (state == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildTransferSummaryCard(
            state,
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 16),
          _buildRecipientCard(
            state,
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 16),
          _buildBreakdownCard(
            state,
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 16),
          _buildPaymentMethodCard(
            state,
          ).animate(delay: 250.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 28),
          _buildTermsNote().animate(delay: 300.ms).fadeIn(),
          const SizedBox(height: 20),
          AppGradientButton(
            text: 'Confirm & Send',
            onPressed: () => setState(() => _showPinConfirm = true),
          ).animate(delay: 350.ms).fadeIn().slideY(begin: 0.1),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTransferSummaryCard(SendMoneyInProgress state) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  Text('🇺🇸', style: const TextStyle(fontSize: 32)),
                  const SizedBox(height: 4),
                  Text(
                    'USD',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        5,
                        (i) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          width: 20,
                          height: 2,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(
                              i.isEven ? 0.8 : 0.3,
                            ),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.flight_takeoff_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sending',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    state.selectedCountry?.flag ?? '🏳️',
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.selectedCountry?.currencyCode ?? '',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You Send',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(state.sendAmount, 'USD'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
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
                    '${state.selectedCountry?.currencySymbol}${AppFormatters.formatAmount(state.receiveAmount)}',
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
        ],
      ),
    );
  }

  Widget _buildRecipientCard(SendMoneyInProgress state) {
    final r = state.selectedRecipient;
    return _SectionCard(
      title: 'Recipient',
      child: r != null
          ? Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      r.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.fullName,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        r.bankName ?? r.mobileMoneyProvider ?? '',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        r.bankAccountNumber ?? r.mobileMoneyNumber ?? '',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  r.countryName,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            )
          : Text(
              'No recipient selected',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textHint,
              ),
            ),
    );
  }

  Widget _buildBreakdownCard(SendMoneyInProgress state) {
    return _SectionCard(
      title: 'Transfer Details',
      child: Column(
        children: [
          _DetailRow(
            label: 'Exchange Rate',
            value: AppFormatters.formatExchangeRate(
              state.exchangeRate,
              'USD',
              state.selectedCountry?.currencyCode ?? '',
            ),
          ),
          _DetailRow(
            label: 'Delivery Method',
            value: state.deliveryMethod == 'bank_transfer'
                ? 'Bank Transfer'
                : 'Mobile Money',
          ),
          _DetailRow(
            label: 'Transfer Fee',
            value: AppFormatters.formatCurrency(state.fee, 'USD'),
          ),
          const Divider(color: AppColors.divider, height: 20),
          _DetailRow(
            label: 'Total You Pay',
            value: AppFormatters.formatCurrency(state.total, 'USD'),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(SendMoneyInProgress state) {
    return _SectionCard(
      title: 'Payment Method',
      child: Row(
        children: [
          Container(
            width: 40,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Center(
              child: Icon(
                Icons.credit_card_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.paymentMethod == 'card'
                      ? 'Visa •••• 4242'
                      : state.paymentMethod == 'bank_account'
                      ? 'Chase Bank •••• 1234'
                      : 'Wallet Balance',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  state.paymentMethod == 'card'
                      ? 'Credit / Debit Card'
                      : state.paymentMethod == 'bank_account'
                      ? 'Bank Account'
                      : 'Available: \$2,450.75',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/payment-method'),
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'By confirming, you agree to our transfer terms. Rates are locked for 30 minutes.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.info,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinConfirmation(
    BuildContext context,
    SendMoneyInProgress? state,
    bool isLoading,
  ) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
          const SizedBox(height: 24),
          Text(
            'Confirm with PIN',
            style: AppTextStyles.headlineLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ).animate(delay: 100.ms).fadeIn(),
          const SizedBox(height: 8),
          Text(
            'Enter your 6-digit PIN to authorize this transfer of ${AppFormatters.formatCurrency(state?.total ?? 0, 'USD')}.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.6,
            ),
          ).animate(delay: 200.ms).fadeIn(),
          const SizedBox(height: 36),
          Text(
            'Enter PIN',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ).animate(delay: 250.ms).fadeIn(),
          const SizedBox(height: 16),
          PinInputWidget(
            length: 6,
            autofocus: true,
            onCompleted: (pin) {
              setState(() => _pin = pin);
              context.read<SendMoneyBloc>().add(
                const SendMoneyConfirmTransfer(),
              );
            },
            onChanged: (pin) => setState(() => _pin = pin),
          ).animate(delay: 300.ms).fadeIn(),
          const SizedBox(height: 32),
          if (isLoading)
            Center(
              child: Column(
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Processing transfer...',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),
          AppButton(
            text: 'Cancel',
            isOutlined: true,
            onPressed: () => setState(() => _showPinConfirm = false),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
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
            title,
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _DetailRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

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
          Text(
            value,
            style: AppTextStyles.labelLarge.copyWith(
              color: bold ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
