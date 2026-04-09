import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/kyc_cubit.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  String _selectedDocType = 'passport';
  final _docNumberCtrl = TextEditingController();
  bool _frontUploaded = false;
  bool _backUploaded = false;
  bool _selfieUploaded = false;

  final List<_DocType> _docTypes = const [
    _DocType(id: 'passport', label: 'Passport', icon: Icons.book_rounded),
    _DocType(
      id: 'national_id',
      label: 'National ID',
      icon: Icons.credit_card_rounded,
    ),
    _DocType(
      id: 'drivers_license',
      label: "Driver's License",
      icon: Icons.drive_eta_rounded,
    ),
  ];

  @override
  void dispose() {
    _docNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Upload Documents', showBack: true),
      body: BlocConsumer<KycCubit, KycState>(
        listener: (context, state) {
          if (state is KycSubmitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Documents submitted for review!'),
                backgroundColor: AppColors.success,
              ),
            );
            context.pop();
          } else if (state is KycError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is KycSubmitting;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildDocTypeSection()
                    .animate(delay: 100.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),
                const SizedBox(height: 24),
                _buildDocNumberSection()
                    .animate(delay: 150.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),
                const SizedBox(height: 24),
                _buildUploadSection()
                    .animate(delay: 200.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),
                const SizedBox(height: 24),
                _buildSelfieSection()
                    .animate(delay: 250.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),
                const SizedBox(height: 24),
                _buildGuidelinesSection()
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),
                const SizedBox(height: 32),
                AppGradientButton(
                  text: isLoading ? 'Submitting...' : 'Submit Documents',
                  onPressed: isLoading ? () {} : _handleSubmit,
                  isLoading: isLoading,
                ).animate(delay: 350.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDocTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Document Type', style: AppTextStyles.heading4),
        const SizedBox(height: 4),
        Text(
          'Select the type of document you want to upload.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: _docTypes.map((doc) {
            final isSelected = _selectedDocType == doc.id;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedDocType = doc.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.08)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.divider,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        doc.icon,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        doc.label,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDocNumberSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Document Number', style: AppTextStyles.heading4),
        const SizedBox(height: 12),
        AppTextField(
          controller: _docNumberCtrl,
          hint: 'Enter document number',
          prefixIcon: const Icon(Icons.numbers_rounded),
          keyboardType: TextInputType.text,
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Document Photos', style: AppTextStyles.heading4),
        const SizedBox(height: 4),
        Text(
          'Upload clear photos of both sides of your document.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildUploadTile(
                label: 'Front Side',
                icon: Icons.image_rounded,
                isUploaded: _frontUploaded,
                onTap: () => setState(() => _frontUploaded = true),
              ),
            ),
            const SizedBox(width: 12),
            if (_selectedDocType != 'passport')
              Expanded(
                child: _buildUploadTile(
                  label: 'Back Side',
                  icon: Icons.image_outlined,
                  isUploaded: _backUploaded,
                  onTap: () => setState(() => _backUploaded = true),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelfieSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Selfie Verification', style: AppTextStyles.heading4),
        const SizedBox(height: 4),
        Text(
          'Take a selfie holding your document next to your face.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        _buildUploadTile(
          label: 'Take Selfie',
          icon: Icons.face_rounded,
          isUploaded: _selfieUploaded,
          onTap: () => setState(() => _selfieUploaded = true),
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildUploadTile({
    required String label,
    required IconData icon,
    required bool isUploaded,
    required VoidCallback onTap,
    bool isFullWidth = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: isFullWidth ? 100 : 120,
        decoration: BoxDecoration(
          color: isUploaded
              ? AppColors.success.withOpacity(0.05)
              : AppColors.primary.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUploaded ? AppColors.success : AppColors.divider,
            width: isUploaded ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isUploaded)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 32,
              )
            else ...[
              Icon(icon, color: AppColors.primary.withOpacity(0.5), size: 32),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.upload_rounded,
                      color: AppColors.primary,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Upload',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              isUploaded ? 'Uploaded' : label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isUploaded ? AppColors.success : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidelinesSection() {
    final guidelines = [
      'Document must be valid and not expired',
      'Photos must be clear and fully visible',
      'Avoid glare, blurs, or cut-off edges',
      'File size should not exceed 5 MB',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.info,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Upload Guidelines',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.info,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...guidelines.map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.circle, size: 6, color: AppColors.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      g,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSubmit() {
    if (_docNumberCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your document number.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    if (!_frontUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload the front side of your document.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    if (!_selfieUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take a selfie for verification.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    context.read<KycCubit>().submitDocument(
      documentType: _selectedDocType,
      documentNumber: _docNumberCtrl.text.trim(),
    );
  }
}

class _DocType {
  final String id;
  final String label;
  final IconData icon;

  const _DocType({required this.id, required this.label, required this.icon});
}
