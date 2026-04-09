import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../send_money/domain/entities/country_entity.dart';
import '../bloc/recipients_cubit.dart';

class AddRecipientScreen extends StatefulWidget {
  const AddRecipientScreen({super.key});

  @override
  State<AddRecipientScreen> createState() => _AddRecipientScreenState();
}

class _AddRecipientScreenState extends State<AddRecipientScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _bankAccountCtrl = TextEditingController();
  final _bankRoutingCtrl = TextEditingController();
  final _mobileProviderCtrl = TextEditingController();
  final _mobileNumberCtrl = TextEditingController();

  CountryEntity? _selectedCountry;
  String _deliveryMethod = 'bank_transfer';
  bool _isSaving = false;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankAccountCtrl.dispose();
    _bankRoutingCtrl.dispose();
    _mobileProviderCtrl.dispose();
    _mobileNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Add Recipient', showBack: true),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPersonalSection()
                  .animate()
                  .fadeIn(duration: 350.ms)
                  .slideY(begin: 0.1),
              const SizedBox(height: 20),
              _buildCountrySection()
                  .animate(delay: 100.ms)
                  .fadeIn()
                  .slideY(begin: 0.1),
              const SizedBox(height: 20),
              _buildDeliveryMethodToggle()
                  .animate(delay: 150.ms)
                  .fadeIn()
                  .slideY(begin: 0.1),
              const SizedBox(height: 20),
              _buildPaymentFields()
                  .animate(delay: 200.ms)
                  .fadeIn()
                  .slideY(begin: 0.1),
              const SizedBox(height: 32),
              AppGradientButton(
                text: _isSaving ? 'Saving...' : 'Save Recipient',
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _onSave,
              ).animate(delay: 250.ms).fadeIn(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalSection() {
    return _Section(
      title: 'Personal Information',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _firstNameCtrl,
                  label: 'First Name',
                  hint: 'John',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  controller: _lastNameCtrl,
                  label: 'Last Name',
                  hint: 'Doe',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _emailCtrl,
            label: 'Email (Optional)',
            hint: 'john@example.com',
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildCountrySection() {
    return _Section(
      title: 'Destination Country',
      child: GestureDetector(
        onTap: _pickCountry,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              if (_selectedCountry != null) ...[
                Text(
                  _selectedCountry!.flag,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedCountry!.name,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _selectedCountry!.currencyCode,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const Icon(
                  Icons.public_rounded,
                  color: AppColors.textHint,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Select country...',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textHint,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeliveryMethodToggle() {
    return _Section(
      title: 'Delivery Method',
      child: Row(
        children: [
          _MethodChip(
            label: 'Bank Transfer',
            icon: Icons.account_balance_rounded,
            selected: _deliveryMethod == 'bank_transfer',
            onTap: () => setState(() => _deliveryMethod = 'bank_transfer'),
          ),
          const SizedBox(width: 12),
          _MethodChip(
            label: 'Mobile Money',
            icon: Icons.phone_android_rounded,
            selected: _deliveryMethod == 'mobile_money',
            onTap: () => setState(() => _deliveryMethod = 'mobile_money'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentFields() {
    if (_deliveryMethod == 'bank_transfer') {
      return _Section(
        title: 'Bank Details',
        child: Column(
          children: [
            AppTextField(
              controller: _bankNameCtrl,
              label: 'Bank Name',
              hint: 'e.g. GTBank, Zenith Bank',
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _bankAccountCtrl,
              label: 'Account Number',
              hint: '0123456789',
              keyboardType: TextInputType.number,
              validator: (v) =>
                  v == null || v.length < 8 ? 'Invalid number' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _bankRoutingCtrl,
              label: 'Routing / Sort Code (Optional)',
              hint: '123456',
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      );
    } else {
      return _Section(
        title: 'Mobile Money Details',
        child: Column(
          children: [
            AppTextField(
              controller: _mobileProviderCtrl,
              label: 'Mobile Money Provider',
              hint: 'e.g. M-Pesa, MTN, Airtel',
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _mobileNumberCtrl,
              label: 'Mobile Number',
              hint: '+234 801 234 5678',
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
          ],
        ),
      );
    }
  }

  void _pickCountry() async {
    final result = await showModalBottomSheet<CountryEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountryPickerSheet(),
    );
    if (result != null) {
      setState(() {
        _selectedCountry = result;
        if (!result.supportedDeliveryMethods.contains(_deliveryMethod)) {
          _deliveryMethod = result.supportedDeliveryMethods.first;
        }
      });
    }
  }

  void _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a destination country'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    await Future.delayed(1200.ms);

    if (!mounted) return;
    context.read<RecipientsBloc>().addRecipient(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      countryCode: _selectedCountry!.code,
      countryName: _selectedCountry!.name,
      deliveryMethod: _deliveryMethod,
      bankName: _deliveryMethod == 'bank_transfer'
          ? _bankNameCtrl.text.trim()
          : null,
      bankAccountNumber: _deliveryMethod == 'bank_transfer'
          ? _bankAccountCtrl.text.trim()
          : null,
      bankRoutingNumber:
          _deliveryMethod == 'bank_transfer' && _bankRoutingCtrl.text.isNotEmpty
          ? _bankRoutingCtrl.text.trim()
          : null,
      mobileMoneyProvider: _deliveryMethod == 'mobile_money'
          ? _mobileProviderCtrl.text.trim()
          : null,
      mobileMoneyNumber: _deliveryMethod == 'mobile_money'
          ? _mobileNumberCtrl.text.trim()
          : null,
    );

    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recipient added!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textHint,
            fontSize: 11,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _MethodChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _MethodChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: 250.ms,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withOpacity(0.1)
                : AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? AppColors.primary : AppColors.textHint,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = CountriesData.all
        .where(
          (c) =>
              c.name.toLowerCase().contains(_query.toLowerCase()) ||
              c.currencyCode.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                'Select Country',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: AppSearchField(
                controller: _ctrl,
                hint: 'Search country...',
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final c = filtered[i];
                  return ListTile(
                    leading: Text(c.flag, style: const TextStyle(fontSize: 28)),
                    title: Text(
                      c.name,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      c.currencyCode,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
