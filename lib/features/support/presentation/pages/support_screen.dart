import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final Set<int> _expandedFaqs = {};
  bool _isSubmitting = false;
  bool _submitted = false;

  final List<_FaqItem> _faqs = const [
    _FaqItem(
      question: 'How long does a transfer take?',
      answer:
          'Transfer times vary by delivery method. Bank transfers typically take 1-3 business days, while mobile money transfers are usually instant or within hours.',
    ),
    _FaqItem(
      question: 'What are the transfer fees?',
      answer:
          'Fees depend on the destination country, transfer amount, and delivery method. You can always see the exact fee before confirming any transfer.',
    ),
    _FaqItem(
      question: 'How do I track my transfer?',
      answer:
          'You can track your transfer in real time from the "Transactions" tab. Each transfer has a unique tracking number and status updates.',
    ),
    _FaqItem(
      question: 'What documents do I need for KYC?',
      answer:
          'You will need a valid government-issued ID (passport, national ID, or driver\'s license) and a selfie. Make sure the document is not expired and photos are clear.',
    ),
    _FaqItem(
      question: 'Can I cancel or modify a transfer?',
      answer:
          'Transfers can only be cancelled before they are processed. Once a transfer is in progress, it cannot be modified. Contact support immediately if you need to cancel.',
    ),
    _FaqItem(
      question: 'How do I add a new recipient?',
      answer:
          'Go to the Recipients tab and tap the + button. Enter their name, country, and payment details. Recipients are saved for future transfers.',
    ),
  ];

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          const SliverCustomAppBar(
            title: 'Help & Support',
            showBack: true,
            expandedHeight: kToolbarHeight,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  _buildContactButtons(context)
                      .animate(delay: 100.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 28),
                  _buildFaqSection()
                      .animate(delay: 200.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 28),
                  _buildTicketSection(context)
                      .animate(delay: 300.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Contact Us', style: AppTextStyles.heading4),
        const SizedBox(height: 4),
        Text(
          'Reach out through your preferred channel.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildContactCard(
                icon: Icons.chat_bubble_rounded,
                label: 'Live Chat',
                subtitle: 'Avg. 2 min response',
                color: AppColors.primary,
                onTap: () => _showComingSoon(context, 'Live Chat'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildContactCard(
                icon: Icons.email_rounded,
                label: 'Email',
                subtitle: 'support@remitapp.com',
                color: AppColors.accent,
                onTap: () => _showComingSoon(context, 'Email'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildContactCard(
                icon: Icons.phone_rounded,
                label: 'Phone',
                subtitle: '+1-800-REMIT',
                color: AppColors.success,
                onTap: () => _showComingSoon(context, 'Phone'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Frequently Asked Questions', style: AppTextStyles.heading4),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: _faqs.asMap().entries.map((e) {
              final isLast = e.key == _faqs.length - 1;
              final isExpanded = _expandedFaqs.contains(e.key);
              final faq = e.value;

              return Column(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        if (isExpanded) {
                          _expandedFaqs.remove(e.key);
                        } else {
                          _expandedFaqs.add(e.key);
                        }
                      });
                    },
                    borderRadius: BorderRadius.vertical(
                      top: e.key == 0 ? const Radius.circular(16) : Radius.zero,
                      bottom: isLast && !isExpanded
                          ? const Radius.circular(16)
                          : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              faq.question,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: isExpanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: EdgeInsets.only(left: 16, right: 16, bottom: 14),
                      child: Text(
                        faq.answer,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                    ),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 200),
                  ),
                  if (!isLast || isExpanded)
                    const Divider(height: 1, color: AppColors.divider),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTicketSection(BuildContext context) {
    if (_submitted) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.success.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'Ticket Submitted!',
              style: AppTextStyles.heading4.copyWith(color: AppColors.success),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ve received your message and will respond within 24 hours.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Submit a Ticket', style: AppTextStyles.heading4),
        const SizedBox(height: 4),
        Text(
          'Describe your issue and we\'ll get back to you within 24 hours.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _subjectCtrl,
          hint: 'Subject',
          prefixIcon: const Icon(Icons.subject_rounded),
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _messageCtrl,
          hint: 'Describe your issue in detail...',
          maxLines: 5,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 20),
        AppGradientButton(
          text: _isSubmitting ? 'Submitting...' : 'Submit Ticket',
          isLoading: _isSubmitting,
          onPressed: _isSubmitting ? () {} : _handleSubmitTicket,
        ),
      ],
    );
  }

  void _handleSubmitTicket() async {
    if (_subjectCtrl.text.trim().isEmpty || _messageCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) {
      setState(() {
        _isSubmitting = false;
        _submitted = true;
      });
    }
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available soon.'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});
}
