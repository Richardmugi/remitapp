import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/pin_input_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identifierController = TextEditingController();
  String _pin = '';
  bool _useEmail = false;
  bool _formValid = false;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  void _onPinChanged(String pin) {
    setState(() {
      _pin = pin;
      _formValid = _identifierController.text.isNotEmpty && pin.length == 6;
    });
  }

  void _login() {
    if (_identifierController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your phone number or email'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    if (_pin.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your 6-digit PIN'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    context.read<AuthBloc>().add(
      AuthLoginWithPin(
        identifier: _identifierController.text.trim(),
        pin: _pin,
      ),
    );
  }

  void _loginWithBiometric() {
    context.read<AuthBloc>().add(const AuthLoginWithBiometric());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go('/home');
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildHeader(),
                    const SizedBox(height: 40),
                    _buildForm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
        ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
        const SizedBox(height: 24),
        Text(
          'Welcome back!',
          style: AppTextStyles.displayMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ).animate(delay: 100.ms).fadeIn().slideX(begin: -0.1, end: 0),
        const SizedBox(height: 8),
        Text(
          'Sign in to your RemitApp account',
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
        ).animate(delay: 200.ms).fadeIn().slideX(begin: -0.1, end: 0),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Toggle
        Row(
              children: [
                _buildToggle('Phone Number', !_useEmail),
                const SizedBox(width: 12),
                _buildToggle('Email', _useEmail),
              ],
            )
            .animate(delay: 300.ms)
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.1, end: 0),
        const SizedBox(height: 20),
        AppTextField(
          label: _useEmail ? 'Email Address' : 'Phone Number',
          hint: _useEmail ? 'you@example.com' : '+1 (000) 000-0000',
          controller: _identifierController,
          keyboardType: _useEmail
              ? TextInputType.emailAddress
              : TextInputType.phone,
          textInputAction: TextInputAction.next,
          onChanged: (v) => setState(() {
            _formValid = v.isNotEmpty && _pin.length == 6;
          }),
          prefixIcon: Icon(
            _useEmail ? Icons.email_outlined : Icons.phone_outlined,
            size: 20,
            color: AppColors.textSecondary,
          ),
        ).animate(delay: 350.ms).fadeIn().slideY(begin: 0.1, end: 0),
        const SizedBox(height: 24),
        Text(
          'Enter PIN',
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ).animate(delay: 400.ms).fadeIn(),
        const SizedBox(height: 12),
        PinInputWidget(
          length: 6,
          onCompleted: _onPinChanged,
          onChanged: _onPinChanged,
        ).animate(delay: 450.ms).fadeIn().slideY(begin: 0.1, end: 0),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.go('/forgot-pin'),
            child: Text(
              'Forgot PIN?',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ).animate(delay: 500.ms).fadeIn(),
        const SizedBox(height: 24),
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return AppGradientButton(
              text: 'Sign In',
              isLoading: isLoading,
              onPressed: isLoading ? null : _login,
            );
          },
        ).animate(delay: 550.ms).fadeIn().slideY(begin: 0.1, end: 0),
        const SizedBox(height: 20),
        _buildBiometricButton()
            .animate(delay: 600.ms)
            .fadeIn()
            .slideY(begin: 0.1, end: 0),
        const SizedBox(height: 32),
        _buildFooter().animate(delay: 650.ms).fadeIn(),
      ],
    );
  }

  Widget _buildToggle(String label, bool isActive) {
    return GestureDetector(
      onTap: () => setState(() => _useEmail = label == 'Email'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: isActive ? Colors.white : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildBiometricButton() {
    return Center(
      child: Column(
        children: [
          Text(
            'or sign in with',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textHint,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _loginWithBiometric,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.fingerprint_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Biometric',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Don't have an account? ",
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          GestureDetector(
            onTap: () => context.go('/register'),
            child: Text(
              'Sign Up',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 14,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
