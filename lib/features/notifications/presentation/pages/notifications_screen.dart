import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/utils/formatters.dart';
import '../bloc/notifications_cubit.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Notifications',
        showBack: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state is NotificationsLoaded && state.unreadCount > 0) {
                return TextButton(
                  onPressed: () =>
                      context.read<NotificationsCubit>().markAllAsRead(),
                  child: Text(
                    'Mark all read',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state is NotificationsLoading) return _buildShimmer();
          if (state is NotificationsError) {
            return AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Error',
              subtitle: state.message,
              actionText: 'Retry',
              onAction: () => context.read<NotificationsCubit>().load(),
            );
          }
          if (state is NotificationsLoaded) {
            if (state.notifications.isEmpty) {
              return const AppEmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'No Notifications',
                subtitle: 'You\'re all caught up!',
              );
            }
            final grouped = _groupByDate(state.notifications);
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: grouped.entries
                  .expand(
                    (e) => [
                      _DateHeader(label: e.key),
                      ...e.value.asMap().entries.map(
                        (ent) => _NotificationTile(
                          notification: ent.value,
                          index: ent.key,
                        ),
                      ),
                    ],
                  )
                  .toList(),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Map<String, List<dynamic>> _groupByDate(List<dynamic> notifications) {
    final map = <String, List<dynamic>>{};
    for (final n in notifications) {
      final key = AppFormatters.formatRelativeDate((n.createdAt as DateTime));
      map.putIfAbsent(key, () => []).add(n);
    }
    return map;
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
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

class _DateHeader extends StatelessWidget {
  final String label;
  const _DateHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.textHint,
          fontSize: 11,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final dynamic notification;
  final int index;
  const _NotificationTile({required this.notification, required this.index});

  @override
  Widget build(BuildContext context) {
    final isUnread = !(notification.isRead as bool);
    final color = _typeColor(notification.type as String);
    final icon = _typeIcon(notification.type as String);

    return GestureDetector(
      onTap: () {
        if (isUnread) {
          context.read<NotificationsCubit>().markAsRead(
            notification.id as String,
          );
        }
      },
      child:
          Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isUnread ? color.withOpacity(0.04) : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isUnread ? color.withOpacity(0.2) : AppColors.border,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  notification.title as String,
                                  style: AppTextStyles.titleSmall.copyWith(
                                    fontWeight: isUnread
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (isUnread)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notification.body as String,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppFormatters.formatRelativeDate(
                              notification.createdAt as DateTime,
                            ),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textHint,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              .animate(delay: Duration(milliseconds: index * 60))
              .fadeIn()
              .slideX(begin: 0.05),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'transfer_success':
        return AppColors.success;
      case 'transfer_processing':
        return AppColors.info;
      case 'rate_alert':
        return AppColors.warning;
      case 'kyc_update':
        return AppColors.primary;
      case 'security':
        return AppColors.error;
      case 'promo':
        return const Color(0xFF9B59B6);
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'transfer_success':
        return Icons.check_circle_rounded;
      case 'transfer_processing':
        return Icons.schedule_rounded;
      case 'rate_alert':
        return Icons.trending_up_rounded;
      case 'kyc_update':
        return Icons.verified_user_rounded;
      case 'security':
        return Icons.security_rounded;
      case 'promo':
        return Icons.local_offer_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }
}
