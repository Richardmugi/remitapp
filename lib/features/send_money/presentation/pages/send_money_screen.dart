import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../domain/entities/country_entity.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _amountController = TextEditingController(text: '');

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SendMoneyBloc, SendMoneyState>(
      listener: (context, state) {
        if (state is SendMoneySuccess) {
          context.push('/transfer-success', extra: state);
        } else if (state is SendMoneyError) {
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

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: CustomAppBar(
            title: 'Send Money',
            showBack: true,
            onBack: () => context.go('/home'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSendingFromSection()
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1),
                const SizedBox(height: 20),
                _buildAmountSection(context, inProgress)
                    .animate(delay: 100.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1),
                const SizedBox(height: 20),
                _buildSendingToSection(context, inProgress)
                    .animate(delay: 200.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1),
                if (inProgress?.selectedCountry != null) ...[
                  const SizedBox(height: 20),
                  _buildExchangeRateSection(inProgress!)
                      .animate(delay: 250.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1),
                ],
                const SizedBox(height: 32),
                AppGradientButton(
                  text: 'Continue',
                  onPressed:
                      inProgress?.selectedCountry != null &&
                          (inProgress?.sendAmount ?? 0) > 0
                      ? () => context.push('/delivery-method')
                      : null,
                ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSendingFromSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You Send',
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Text('🇺🇸', style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'United States',
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'USD • US Dollar',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Default',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmountSection(BuildContext context, SendMoneyInProgress? state) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Text(
            'Enter Amount (USD)',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '\$',
                style: AppTextStyles.amountLarge.copyWith(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 32,
                ),
              ),
              const SizedBox(width: 4),
              IntrinsicWidth(
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.amountLarge.copyWith(
                    color: Colors.white,
                    fontSize: 44,
                  ),
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    hintStyle: TextStyle(
                      color: Colors.white38,
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  onChanged: (v) {
                    final amount = double.tryParse(v) ?? 0.0;
                    context.read<SendMoneyBloc>().add(
                      SendMoneyAmountChanged(amount: amount),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Quick amounts
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [50, 100, 200, 500]
                .map(
                  (a) => _QuickAmountChip(
                    amount: a,
                    onTap: () {
                      _amountController.text = a.toString();
                      context.read<SendMoneyBloc>().add(
                        SendMoneyAmountChanged(amount: a.toDouble()),
                      );
                    },
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSendingToSection(
    BuildContext context,
    SendMoneyInProgress? state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'They Receive',
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => context.push('/select-country'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: state?.selectedCountry != null
                    ? AppColors.primaryLight.withOpacity(0.4)
                    : AppColors.border,
              ),
            ),
            child: state?.selectedCountry != null
                ? _buildSelectedCountry(state!.selectedCountry!)
                : _buildSelectCountryPlaceholder(),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedCountry(CountryEntity country) {
    return Row(
      children: [
        Text(country.flag, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              country.name,
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${country.currencyCode} • ${country.currencyName}',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          'Change',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 12,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildSelectCountryPlaceholder() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.flag_outlined,
            color: AppColors.textHint,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Select destination country',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textHint,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: AppColors.textHint,
        ),
      ],
    );
  }

  Widget _buildExchangeRateSection(SendMoneyInProgress state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildRateRow(
            'Exchange Rate',
            state.isLoadingRate
                ? 'Loading...'
                : AppFormatters.formatExchangeRate(
                    state.exchangeRate,
                    'USD',
                    state.selectedCountry!.currencyCode,
                  ),
            iconColor: AppColors.info,
          ),
          const Divider(color: AppColors.divider, height: 20),
          _buildRateRow(
            'Transfer Fee',
            AppFormatters.formatCurrency(state.fee, 'USD'),
            iconColor: AppColors.warning,
          ),
          const Divider(color: AppColors.divider, height: 20),
          _buildRateRow(
            'They Receive',
            state.sendAmount > 0
                ? '${state.selectedCountry!.currencySymbol}${AppFormatters.formatAmount(state.receiveAmount)}'
                : '—',
            iconColor: AppColors.success,
            bold: true,
          ),
          const Divider(color: AppColors.divider, height: 20),
          _buildRateRow(
            'Total You Pay',
            AppFormatters.formatCurrency(state.total, 'USD'),
            iconColor: AppColors.primary,
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRateRow(
    String label,
    String value, {
    required Color iconColor,
    bool bold = false,
  }) {
    return Row(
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
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  final int amount;
  final VoidCallback onTap;
  const _QuickAmountChip({required this.amount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Text(
          '\$$amount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
