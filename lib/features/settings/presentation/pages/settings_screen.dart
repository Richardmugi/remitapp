import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'English';
  String _selectedCurrency = 'USD';
  bool _pushNotificationsEnabled = true;
  bool _emailNotificationsEnabled = true;
  bool _transactionAlertsEnabled = true;

  final List<_LanguageOption> _languages = const [
    _LanguageOption(code: 'en', name: 'English', flag: '🇺🇸'),
    _LanguageOption(code: 'fr', name: 'French', flag: '🇫🇷'),
    _LanguageOption(code: 'es', name: 'Spanish', flag: '🇪🇸'),
    _LanguageOption(code: 'ar', name: 'Arabic', flag: '🇸🇦'),
    _LanguageOption(code: 'pt', name: 'Portuguese', flag: '🇧🇷'),
    _LanguageOption(code: 'zh', name: 'Chinese', flag: '🇨🇳'),
  ];

  final List<String> _currencies = [
    'USD',
    'EUR',
    'GBP',
    'CAD',
    'AUD',
    'NGN',
    'KES',
    'GHS',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          const SliverCustomAppBar(
            title: 'Settings',
            showBack: true,
            expandedHeight: kToolbarHeight,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  _buildLanguageSection(context)
                      .animate(delay: 100.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 20),
                  _buildCurrencySection(context)
                      .animate(delay: 150.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 20),
                  _buildNotificationsSection()
                      .animate(delay: 200.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 20),
                  _buildDisplaySection()
                      .animate(delay: 250.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 20),
                  _buildAboutSection(context)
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

  Widget _buildLanguageSection(BuildContext context) {
    return _SettingsCard(
      title: 'Language',
      icon: Icons.language_rounded,
      iconColor: AppColors.primary,
      child: Column(
        children: _languages.map((lang) {
          final isSelected = _selectedLanguage == lang.name;
          return InkWell(
            onTap: () => setState(() => _selectedLanguage = lang.name),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text(lang.flag, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lang.name,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCurrencySection(BuildContext context) {
    return _SettingsCard(
      title: 'Default Currency',
      icon: Icons.currency_exchange_rounded,
      iconColor: AppColors.accent,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _currencies.map((currency) {
          final isSelected = _selectedCurrency == currency;
          return GestureDetector(
            onTap: () => setState(() => _selectedCurrency = currency),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.divider,
                ),
              ),
              child: Text(
                currency,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNotificationsSection() {
    return _SettingsCard(
      title: 'Notifications',
      icon: Icons.notifications_rounded,
      iconColor: AppColors.info,
      child: Column(
        children: [
          _buildToggleTile(
            title: 'Push Notifications',
            subtitle: 'Receive real-time alerts',
            value: _pushNotificationsEnabled,
            onChanged: (v) => setState(() => _pushNotificationsEnabled = v),
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildToggleTile(
            title: 'Email Notifications',
            subtitle: 'Updates via email',
            value: _emailNotificationsEnabled,
            onChanged: (v) => setState(() => _emailNotificationsEnabled = v),
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildToggleTile(
            title: 'Transaction Alerts',
            subtitle: 'Notified when transfers complete',
            value: _transactionAlertsEnabled,
            onChanged: (v) => setState(() => _transactionAlertsEnabled = v),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplaySection() {
    return _SettingsCard(
      title: 'Display',
      icon: Icons.palette_rounded,
      iconColor: AppColors.secondary,
      child: Column(
        children: [
          _buildComingSoonTile(
            icon: Icons.dark_mode_rounded,
            title: 'Dark Mode',
            subtitle: 'Switch to dark theme',
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildComingSoonTile(
            icon: Icons.text_fields_rounded,
            title: 'Text Size',
            subtitle: 'Adjust font size',
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return _SettingsCard(
      title: 'About',
      icon: Icons.info_outline_rounded,
      iconColor: AppColors.textSecondary,
      child: Column(
        children: [
          _buildAboutTile(
            title: 'App Version',
            trailing: const Text(
              'v1.0.0',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildAboutTile(
            title: 'Terms of Service',
            isLink: true,
            onTap: () {},
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildAboutTile(title: 'Privacy Policy', isLink: true, onTap: () {}),
          const Divider(height: 1, color: AppColors.divider),
          _buildAboutTile(
            title: 'Licenses',
            isLink: true,
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'RemitApp',
              applicationVersion: '1.0.0',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Soon',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutTile({
    required String title,
    Widget? trailing,
    bool isLink = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            trailing ??
                (isLink
                    ? Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondary.withOpacity(0.5),
                        size: 20,
                      )
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _LanguageOption {
  final String code;
  final String name;
  final String flag;

  const _LanguageOption({
    required this.code,
    required this.name,
    required this.flag,
  });
}
