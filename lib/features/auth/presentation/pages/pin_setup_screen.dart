import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/pin_input_widget.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  int _step = 0; // 0 = enter pin, 1 = confirm pin
  String _pin = '';
  String _confirmPin = '';
  bool _pinsMatch = true;

  void _onPinEntered(String pin) {
    if (_step == 0) {
      setState(() {
        _pin = pin;
        _step = 1;
      });
    } else {
      setState(() {
        _confirmPin = pin;
        _pinsMatch = pin == _pin;
      });
    }
  }

  void _submit() {
    if (_pin == _confirmPin) {
      context.read<AuthBloc>().add(
        AuthSetPin(pin: _pin, confirmPin: _confirmPin),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthPinSet) {
          context.go('/home');
        } else if (state is AuthError) {
          setState(() {
            _step = 0;
            _pin = '';
            _confirmPin = '';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                // Step indicators
                Row(
                  children: [
                    _buildStep(0, 'Create PIN'),
                    const SizedBox(width: 8),
                    Container(height: 1, width: 30, color: AppColors.border),
                    const SizedBox(width: 8),
                    _buildStep(1, 'Confirm PIN'),
                  ],
                ).animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 32),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Column(
                    key: ValueKey(_step),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _step == 0 ? 'Create Your PIN' : 'Confirm Your PIN',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _step == 0
                            ? 'This 6-digit PIN secures your account and authorizes transfers.'
                            : 'Re-enter your PIN to confirm it.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Column(
                    key: ValueKey('pin_$_step'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _step == 0 ? 'Enter PIN' : 'Confirm PIN',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PinInputWidget(
                        key: ValueKey(_step),
                        length: 6,
                        autofocus: true,
                        onCompleted: _onPinEntered,
                        onChanged: (p) {
                          if (_step == 1) setState(() => _confirmPin = p);
                        },
                      ),
                      if (!_pinsMatch && _confirmPin.length == 6) ...[
                        const SizedBox(height: 12),
                        Text(
                          'PINs do not match. Please try again.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                if (_step == 1)
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final isLoading = state is AuthLoading;
                      return AppGradientButton(
                        text: 'Set PIN & Continue',
                        isLoading: isLoading,
                        onPressed: _confirmPin.length == 6 && !isLoading
                            ? _submit
                            : null,
                      ).animate().fadeIn().slideY(begin: 0.1);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(int step, String label) {
    final isActive = _step >= step;
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Center(
            child: isActive && _step > step
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : Text(
                    '${step + 1}',
                    style: TextStyle(
                      color: isActive ? Colors.white : AppColors.textHint,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: isActive ? AppColors.primary : AppColors.textHint,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
