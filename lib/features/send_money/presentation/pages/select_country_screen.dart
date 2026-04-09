import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/country_entity.dart';
import '../bloc/send_money_bloc.dart';
import '../bloc/send_money_event.dart';

class SelectCountryScreen extends StatefulWidget {
  const SelectCountryScreen({super.key});

  @override
  State<SelectCountryScreen> createState() => _SelectCountryScreenState();
}

class _SelectCountryScreenState extends State<SelectCountryScreen> {
  final _searchCtrl = TextEditingController();
  List<CountryEntity> _filtered = CountriesData.all;
  String _search = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search_(String query) {
    setState(() {
      _search = query;
      _filtered = query.isEmpty
          ? CountriesData.all
          : CountriesData.all.where((c) {
              final q = query.toLowerCase();
              return c.name.toLowerCase().contains(q) ||
                  c.currencyCode.toLowerCase().contains(q) ||
                  c.currencyName.toLowerCase().contains(q);
            }).toList();
    });
  }

  void _select(CountryEntity country) {
    context.read<SendMoneyBloc>().add(SendMoneySelectCountry(country: country));
    context.read<SendMoneyBloc>().add(
      SendMoneyLoadExchangeRate(
        fromCurrency: 'USD',
        toCurrency: country.currencyCode,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final popularCodes = ['NG', 'KE', 'GH', 'IN', 'PH', 'ZA'];
    final popular = CountriesData.all
        .where((c) => popularCodes.contains(c.code))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Select Country', showBack: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppSearchField(
              controller: _searchCtrl,
              hint: 'Search country or currency...',
              onChanged: _search_,
              onClear: () => _search_(''),
            ),
          ).animate().fadeIn(),
          Expanded(
            child: _search.isEmpty
                ? _buildWithPopular(popular)
                : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildWithPopular(List<CountryEntity> popular) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        _buildSectionHeader('Popular Destinations'),
        ...popular.asMap().entries.map(
          (e) =>
              _CountryListItem(country: e.value, onTap: () => _select(e.value))
                  .animate(delay: Duration(milliseconds: 50 * e.key))
                  .fadeIn()
                  .slideX(begin: 0.05, end: 0),
        ),
        const SizedBox(height: 8),
        _buildSectionHeader('All Countries'),
        ...CountriesData.all.asMap().entries.map(
          (e) =>
              _CountryListItem(country: e.value, onTap: () => _select(e.value)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSearchResults() {
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              'No countries found',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _filtered.length,
      itemBuilder: (context, i) => _CountryListItem(
        country: _filtered[i],
        onTap: () => _select(_filtered[i]),
      ).animate(delay: Duration(milliseconds: 30 * i)).fadeIn(),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.overline.copyWith(
          color: AppColors.textHint,
          letterSpacing: 1.5,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _CountryListItem extends StatelessWidget {
  final CountryEntity country;
  final VoidCallback onTap;

  const _CountryListItem({required this.country, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Center(
                child: Text(country.flag, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${country.currencyCode} • ${country.phoneCode}',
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    country.currencyCode,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: country.supportedDeliveryMethods.map((m) {
                    final icon = m == 'bank_transfer'
                        ? Icons.account_balance_outlined
                        : Icons.phone_android_outlined;
                    return Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(icon, size: 12, color: AppColors.textHint),
                    );
                  }).toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
