import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/recipients_bloc.dart';
import '../bloc/recipients_cubit.dart';

class RecipientsScreen extends StatefulWidget {
  const RecipientsScreen({super.key});

  @override
  State<RecipientsScreen> createState() => _RecipientsScreenState();
}

class _RecipientsScreenState extends State<RecipientsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<RecipientsBloc>().loadRecipients();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Recipients',
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded),
            onPressed: () => context.push('/add-recipient'),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: AppSearchField(
              hint: 'Search by name, country, or bank...',
              onChanged: (q) =>
                  context.read<RecipientsBloc>().searchRecipients(q),
            ),
          ),
          Expanded(
            child: BlocBuilder<RecipientsBloc, RecipientsState>(
              builder: (context, state) {
                if (state is RecipientsLoading) {
                  return _buildShimmer();
                }
                if (state is RecipientsError) {
                  return AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Oops!',
                    subtitle: state.message,
                    actionText: 'Retry',
                    onAction: () =>
                        context.read<RecipientsBloc>().loadRecipients(),
                  );
                }
                if (state is RecipientsLoaded) {
                  final favorites = state.recipients
                      .where((r) => r.isFavorite)
                      .toList();
                  final others = state.recipients
                      .where((r) => !r.isFavorite)
                      .toList();

                  if (state.recipients.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'No Recipients Yet',
                      subtitle:
                          'Add your first recipient to send money faster.',
                      actionText: 'Add Recipient',
                      onAction: () => context.push('/add-recipient'),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      if (favorites.isNotEmpty) ...[
                        _buildSectionHeader('Favorites'),
                        ...favorites.asMap().entries.map(
                          (e) =>
                              _RecipientTile(recipient: e.value, index: e.key),
                        ),
                      ],
                      if (others.isNotEmpty) ...[
                        _buildSectionHeader('All Recipients'),
                        ...others.asMap().entries.map(
                          (e) => _RecipientTile(
                            recipient: e.value,
                            index:
                                e.key +
                                (favorites.isNotEmpty ? favorites.length : 0),
                          ),
                        ),
                      ],
                      const SizedBox(height: 80),
                    ],
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-recipient'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: Text(
          'Add Recipient',
          style: AppTextStyles.labelLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.textHint,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppShimmer(
          width: double.infinity,
          height: 72,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class _RecipientTile extends StatelessWidget {
  final dynamic recipient;
  final int index;
  const _RecipientTile({required this.recipient, required this.index});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(recipient.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.errorLight,
        child: const Icon(Icons.delete_rounded, color: AppColors.error),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Recipient'),
            content: Text(
              'Are you sure you want to delete ${recipient.fullName}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        context.read<RecipientsBloc>().deleteRecipient(recipient.id);
      },
      child: GestureDetector(
        onTap: () =>
            context.push('/recipients/${recipient.id}', extra: recipient),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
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
                    recipient.initials,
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
                      recipient.fullName,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${recipient.countryName} · ${recipient.bankName ?? recipient.mobileMoneyProvider ?? ''}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(
                      recipient.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: recipient.isFavorite
                          ? AppColors.warning
                          : AppColors.textHint,
                      size: 20,
                    ),
                    onPressed: () => context
                        .read<RecipientsBloc>()
                        .toggleFavorite(recipient.id),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Text(
                    recipient.deliveryMethod == 'bank_transfer'
                        ? 'Bank'
                        : 'Mobile',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textHint,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ).animate(delay: Duration(milliseconds: index * 60)).fadeIn().slideX(begin: 0.05),
    );
  }
}
