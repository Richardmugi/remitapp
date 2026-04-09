import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionDetailScreen extends StatelessWidget {
  final TransactionEntity transaction;
  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Transaction Details', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildStatusHeader()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.08),
            const SizedBox(height: 16),
            _buildAmountCard()
                .animate(delay: 100.ms)
                .fadeIn()
                .slideY(begin: 0.08),
            const SizedBox(height: 16),
            _buildTimeline()
                .animate(delay: 150.ms)
                .fadeIn()
                .slideY(begin: 0.08),
            const SizedBox(height: 16),
            _buildDetailsCard(
              context,
            ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.08),
            const SizedBox(height: 24),
            if (!transaction.isFailed)
              AppGradientButton(
                text: 'View Receipt',
                onPressed: () => context.push(
                  '/receipt/${transaction.id}',
                  extra: transaction,
                ),
              ).animate(delay: 300.ms).fadeIn(),
            const SizedBox(height: 12),
            AppButton(
              text: 'Share Details',
              isOutlined: true,
              prefix: const Icon(Icons.share_rounded),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sharing details...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ).animate(delay: 350.ms).fadeIn(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    final isCompleted = transaction.isCompleted;
    final isFailed = transaction.isFailed;
    final statusColor = isCompleted
        ? AppColors.success
        : isFailed
        ? AppColors.error
        : AppColors.warning;

    final icon = isCompleted
        ? Icons.check_circle_rounded
        : isFailed
        ? Icons.cancel_rounded
        : Icons.schedule_rounded;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor, size: 26),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _capitalize(transaction.status),
                style: AppTextStyles.headlineMedium.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                transaction.isCompleted
                    ? 'Transfer completed successfully'
                    : transaction.isFailed
                    ? transaction.failureReason ?? 'Transfer failed'
                    : 'Transfer in progress',
                style: AppTextStyles.bodySmall.copyWith(
                  color: statusColor.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmountCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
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
                    AppFormatters.formatCurrency(
                      transaction.sentAmount,
                      transaction.sentCurrency,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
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
                    'They Received',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(
                      transaction.receivedAmount,
                      transaction.receivedCurrency,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${transaction.recipientCountryFlag} ${transaction.recipientName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                AppFormatters.formatExchangeRate(
                  transaction.exchangeRate,
                  transaction.sentCurrency,
                  transaction.receivedCurrency,
                ),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final steps = _buildTimelineSteps();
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
            'Transfer Timeline',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...steps.asMap().entries.map((e) {
            final step = e.value;
            final isLast = e.key == steps.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: step['active'] as bool
                            ? AppColors.primary
                            : AppColors.border,
                        shape: BoxShape.circle,
                      ),
                      child: step['active'] as bool
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 12,
                            )
                          : null,
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 32,
                        color: step['active'] as bool
                            ? AppColors.primary.withOpacity(0.3)
                            : AppColors.border,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step['label'] as String,
                          style: AppTextStyles.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: step['active'] as bool
                                ? AppColors.textPrimary
                                : AppColors.textHint,
                            fontSize: 13,
                          ),
                        ),
                        if (step['time'] != null)
                          Text(
                            step['time'] as String,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _buildTimelineSteps() {
    final created = AppFormatters.formatRelativeDate(transaction.createdAt);
    final completed = transaction.completedAt != null
        ? AppFormatters.formatRelativeDate(transaction.completedAt!)
        : null;

    final isFailed = transaction.isFailed;
    final isCompleted = transaction.isCompleted;

    return [
      {'label': 'Transfer Initiated', 'time': created, 'active': true},
      {
        'label': 'Payment Confirmed',
        'time': isCompleted || transaction.isPending ? created : null,
        'active': isCompleted || transaction.isPending,
      },
      {
        'label': isFailed ? 'Transfer Failed' : 'Processing',
        'time': isCompleted ? created : null,
        'active': isCompleted || isFailed,
      },
      {'label': 'Delivered', 'time': completed, 'active': isCompleted},
    ];
  }

  Widget _buildDetailsCard(BuildContext context) {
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
            'Transaction Details',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Reference',
            value: transaction.referenceNumber ?? '—',
          ),
          _TappableDetailRow(
            label: 'Transaction ID',
            value: transaction.id,
            onTap: () {
              Clipboard.setData(ClipboardData(text: transaction.id));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transaction ID copied'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          _DetailRow(
            label: 'Fee',
            value: AppFormatters.formatCurrency(
              transaction.fee,
              transaction.sentCurrency,
            ),
          ),
          _DetailRow(
            label: 'Total Sent',
            value: AppFormatters.formatCurrency(
              transaction.totalSent,
              transaction.sentCurrency,
            ),
            bold: true,
          ),
          _DetailRow(
            label: 'Delivery Method',
            value: transaction.deliveryMethod == 'bank_transfer'
                ? 'Bank Transfer'
                : 'Mobile Money',
          ),
          _DetailRow(
            label: 'Payment Method',
            value: _capitalize(transaction.paymentMethod),
          ),
          if (transaction.note != null)
            _DetailRow(label: 'Note', value: transaction.note!),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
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
              color: AppColors.textPrimary,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _TappableDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _TappableDetailRow({
    required this.label,
    required this.value,
    required this.onTap,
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
          GestureDetector(
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  _truncate(value),
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.copy_rounded,
                  color: AppColors.primary,
                  size: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _truncate(String s) => s.length > 12 ? '${s.substring(0, 8)}...' : s;
}
