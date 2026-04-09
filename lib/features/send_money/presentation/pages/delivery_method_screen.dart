import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/send_money_bloc.dart';
import '../bloc/send_money_event.dart';
import '../bloc/send_money_state.dart';

class DeliveryMethodScreen extends StatefulWidget {
  const DeliveryMethodScreen({super.key});

  @override
  State<DeliveryMethodScreen> createState() => _DeliveryMethodScreenState();
}

class _DeliveryMethodScreenState extends State<DeliveryMethodScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SendMoneyBloc, SendMoneyState>(
      builder: (context, state) {
        final inProgress = state as SendMoneyInProgress;
        final methods = _getAvailableMethods(inProgress);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: const CustomAppBar(title: 'Delivery Method', showBack: true),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How should ${inProgress.selectedCountry?.name ?? 'the recipient'} receive the money?',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ).animate().fadeIn(),
                const SizedBox(height: 24),
                ...methods.asMap().entries.map(
                  (e) =>
                      _DeliveryMethodCard(
                            method: e.value,
                            isSelected: inProgress.deliveryMethod == e.value.id,
                            onTap: () {
                              context.read<SendMoneyBloc>().add(
                                SendMoneySelectDeliveryMethod(
                                  method: e.value.id,
                                ),
                              );
                            },
                          )
                          .animate(delay: Duration(milliseconds: 100 * e.key))
                          .fadeIn()
                          .slideY(begin: 0.1, end: 0),
                ),
                const Spacer(),
                AppGradientButton(
                  text: 'Continue',
                  onPressed: () => context.push('/select-recipient'),
                ).animate(delay: 300.ms).fadeIn(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  List<_DeliveryMethod> _getAvailableMethods(SendMoneyInProgress state) {
    final all = [
      _DeliveryMethod(
        id: 'bank_transfer',
        title: 'Bank Transfer',
        subtitle: 'Direct to recipient\'s bank account',
        icon: Icons.account_balance_rounded,
        timing: '1-3 business days',
        fee: '\$2.99',
        color: AppColors.primary,
      ),
      _DeliveryMethod(
        id: 'mobile_money',
        title: 'Mobile Money',
        subtitle: 'M-Pesa, MTN, Airtel Money & more',
        icon: Icons.phone_android_rounded,
        timing: 'Same day / instant',
        fee: '\$1.99',
        color: AppColors.success,
      ),
    ];

    final supported = state.selectedCountry?.supportedDeliveryMethods ?? [];
    return all.where((m) => supported.contains(m.id)).toList();
  }
}

class _DeliveryMethod {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String timing;
  final String fee;
  final Color color;

  const _DeliveryMethod({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.timing,
    required this.fee,
    required this.color,
  });
}

class _DeliveryMethodCard extends StatelessWidget {
  final _DeliveryMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  const _DeliveryMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.04)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: method.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(method.icon, color: method.color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.title,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    method.subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.schedule_rounded,
                        label: method.timing,
                        color: AppColors.info,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.local_offer_outlined,
                        label: 'Fee: ${method.fee}',
                        color: AppColors.success,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
