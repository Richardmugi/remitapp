import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;
  final bool showLogo;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final VoidCallback? onBack;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.showBack = true,
    this.showLogo = false,
    this.backgroundColor,
    this.foregroundColor,
    this.onBack,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.background,
      foregroundColor: foregroundColor ?? AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: _buildLeading(context),
      automaticallyImplyLeading: false,
      title:
          titleWidget ??
          (title != null
              ? Text(
                  title!,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: foregroundColor ?? AppColors.textPrimary,
                    fontSize: 17,
                  ),
                )
              : showLogo
              ? _buildLogo()
              : null),
      actions: actions,
      bottom:
          bottom ??
          PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: AppColors.divider),
          ),
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (leading != null) return leading;
    if (showBack) {
      return GestureDetector(
        onTap: onBack ?? () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: AppColors.textPrimary,
          ),
        ),
      );
    }
    return null;
  }

  Widget _buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.send_rounded, color: Colors.white, size: 14),
        ),
        const SizedBox(width: 8),
        const Text(
          'RemitApp',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 1.0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }
}

class SliverCustomAppBar extends StatelessWidget {
  final String? title;
  final List<Widget>? actions;
  final bool pinned;
  final bool floating;
  final Widget? flexibleSpace;
  final double expandedHeight;
  final bool showBack;

  const SliverCustomAppBar({
    super.key,
    this.title,
    this.actions,
    this.pinned = true,
    this.floating = false,
    this.flexibleSpace,
    this.expandedHeight = 200,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      pinned: pinned,
      floating: floating,
      expandedHeight: expandedHeight,
      automaticallyImplyLeading: false,
      leading: showBack
          ? GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            )
          : null,
      title: title != null
          ? Text(
              title!,
              style: AppTextStyles.headlineSmall.copyWith(fontSize: 17),
            )
          : null,
      centerTitle: true,
      actions: actions,
      flexibleSpace: flexibleSpace,
    );
  }
}
