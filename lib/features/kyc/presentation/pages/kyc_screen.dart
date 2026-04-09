import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/kyc_cubit.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  @override
  void initState() {
    super.initState();
    context.read<KycCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          const SliverCustomAppBar(
            title: 'KYC Verification',
            showBack: true,
            expandedHeight: kToolbarHeight,
          ),
          SliverToBoxAdapter(
            child: BlocBuilder<KycCubit, KycState>(
              builder: (context, state) {
                if (state is KycLoading || state is KycInitial) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (state is KycError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(state.message, style: AppTextStyles.bodyMedium),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () => context.read<KycCubit>().load(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final loaded = state as KycLoaded;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      _buildStatusCard(loaded)
                          .animate(delay: 100.ms)
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 28),
                      _buildStepsSection(context, loaded)
                          .animate(delay: 200.ms)
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 32),
                      if (loaded.canSubmit)
                        _buildCTA(
                          context,
                          loaded,
                        ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
                      const SizedBox(height: 100),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(KycLoaded state) {
    final info = _statusInfo(state.overallStatus);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [info.color, info.color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: info.color.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(info.icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.title,
                  style: AppTextStyles.heading4.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  info.subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsSection(BuildContext context, KycLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Verification Steps', style: AppTextStyles.heading4),
        const SizedBox(height: 16),
        ...state.steps.asMap().entries.map((e) {
          final isLast = e.key == state.steps.length - 1;
          return _buildStepTile(context, e.value, e.key + 1, isLast);
        }),
      ],
    );
  }

  Widget _buildStepTile(
    BuildContext context,
    KycStep step,
    int number,
    bool isLast,
  ) {
    final color = _stepColor(step.status);
    final icon = _stepIcon(step.status);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Center(
                  child: step.isCompleted
                      ? Icon(icon, color: color, size: 18)
                      : Text(
                          '$number',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: step.isCompleted
                        ? AppColors.success
                        : AppColors.divider,
                  ),
                ),
              if (isLast) const SizedBox(height: 0),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _buildStepBadge(step.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (step.rejectionReason != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.error.withOpacity(0.2),
                        ),
                      ),
                      child: Text(
                        step.rejectionReason!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'completed':
        color = AppColors.success;
        label = 'Done';
        break;
      case 'in_progress':
        color = AppColors.info;
        label = 'Active';
        break;
      case 'action_required':
        color = AppColors.error;
        label = 'Action Required';
        break;
      default:
        color = AppColors.textSecondary;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCTA(BuildContext context, KycLoaded state) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => context.push('/kyc/document-upload'),
        icon: const Icon(Icons.upload_file_rounded, color: Colors.white),
        label: Text(
          'Continue Verification',
          style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Color _stepColor(String status) {
    switch (status) {
      case 'completed':
        return AppColors.success;
      case 'in_progress':
        return AppColors.info;
      case 'action_required':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _stepIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_rounded;
      case 'in_progress':
        return Icons.hourglass_empty_rounded;
      case 'action_required':
        return Icons.warning_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  _StatusInfo _statusInfo(String status) {
    switch (status) {
      case 'verified':
        return _StatusInfo(
          title: 'Fully Verified',
          subtitle: 'Your identity has been verified successfully.',
          color: AppColors.success,
          icon: Icons.verified_rounded,
        );
      case 'pending_review':
        return _StatusInfo(
          title: 'Under Review',
          subtitle: 'Your documents are being reviewed (1-3 business days).',
          color: AppColors.info,
          icon: Icons.hourglass_empty_rounded,
        );
      case 'rejected':
        return _StatusInfo(
          title: 'Verification Failed',
          subtitle: 'Some documents need to be resubmitted.',
          color: AppColors.error,
          icon: Icons.cancel_rounded,
        );
      case 'in_progress':
        return _StatusInfo(
          title: 'In Progress',
          subtitle: 'Complete all steps to verify your identity.',
          color: AppColors.warning,
          icon: Icons.shield_outlined,
        );
      default:
        return _StatusInfo(
          title: 'Not Started',
          subtitle: 'Start the verification process to unlock full features.',
          color: AppColors.textSecondary,
          icon: Icons.shield_outlined,
        );
    }
  }
}

class _StatusInfo {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _StatusInfo({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });
}
