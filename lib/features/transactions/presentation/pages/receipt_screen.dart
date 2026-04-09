import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/transaction_entity.dart';

class ReceiptScreen extends StatelessWidget {
  final TransactionEntity transaction;
  const ReceiptScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF0F4),
      appBar: const CustomAppBar(title: 'Receipt', showBack: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: _buildReceiptCard()
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.08),
              ),
            ),
            const SizedBox(height: 16),
            AppGradientButton(
              text: 'Download Receipt',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Receipt downloaded to gallery'),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ).animate(delay: 300.ms).fadeIn(),
            const SizedBox(height: 10),
            AppButton(
              text: 'Share Receipt',
              isOutlined: true,
              prefix: const Icon(Icons.share_rounded),
              onPressed: () {},
            ).animate(delay: 350.ms).fadeIn(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildReceiptHeader(),
          _buildDottedDivider(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildAmountSection(),
                const SizedBox(height: 20),
                const Divider(color: Color(0xFFEEF0F4), height: 1),
                const SizedBox(height: 16),
                _buildDetailRows(),
                const SizedBox(height: 20),
                _buildBarcodeSection(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'RemitApp',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'RECEIPT',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    transaction.referenceNumber ?? transaction.id,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Transfer Successful',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppFormatters.formatRelativeDate(transaction.createdAt),
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDottedDivider() {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: Color(0xFFEEF0F4),
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, constraints) {
              final count = (constraints.maxWidth / 12).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  count,
                  (_) => Container(
                    width: 5,
                    height: 2,
                    color: const Color(0xFFDDE0E8),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: Color(0xFFEEF0F4),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                Text(
                  'You Sent',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  AppFormatters.formatCurrency(
                    transaction.sentAmount,
                    transaction.sentCurrency,
                  ),
                  style: AppTextStyles.headlineLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
            ),
            Column(
              children: [
                Text(
                  'They Received',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  AppFormatters.formatCurrency(
                    transaction.receivedAmount,
                    transaction.receivedCurrency,
                  ),
                  style: AppTextStyles.headlineLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.successLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '1 ${transaction.sentCurrency} = ${transaction.exchangeRate} ${transaction.receivedCurrency}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRows() {
    return Column(
      children: [
        _Row(label: 'Recipient', value: transaction.recipientName),
        _Row(
          label: 'Country',
          value:
              '${transaction.recipientCountryFlag} ${transaction.recipientCountry}',
        ),
        _Row(
          label: 'Delivery',
          value: transaction.deliveryMethod == 'bank_transfer'
              ? 'Bank Transfer'
              : 'Mobile Money',
        ),
        _Row(
          label: 'Fee',
          value: AppFormatters.formatCurrency(
            transaction.fee,
            transaction.sentCurrency,
          ),
        ),
        _Row(
          label: 'Total Paid',
          value: AppFormatters.formatCurrency(
            transaction.totalSent,
            transaction.sentCurrency,
          ),
          bold: true,
        ),
        _Row(label: 'Date', value: _formatDateTime(transaction.createdAt)),
      ],
    );
  }

  Widget _buildBarcodeSection() {
    return Column(
      children: [
        const Divider(color: Color(0xFFEEF0F4), height: 1),
        const SizedBox(height: 16),
        Container(
          height: 56,
          width: double.infinity,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
          child: CustomPaint(painter: _BarcodePainter()),
        ),
        const SizedBox(height: 8),
        Text(
          transaction.id,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textHint,
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _Row({required this.label, required this.value, this.bold = false});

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

class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = 1.5;

    final seed = 42;
    final barCount = 60;
    final barWidth = size.width / (barCount * 1.8);
    double x = 0;

    for (int i = 0; i < barCount; i++) {
      final height = size.height * (0.5 + ((seed * (i + 1)) % 5) * 0.1);
      final gap = size.width / barCount;
      canvas.drawLine(
        Offset(x + barWidth / 2, (size.height - height) / 2),
        Offset(x + barWidth / 2, (size.height + height) / 2),
        paint,
      );
      x += gap;
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
