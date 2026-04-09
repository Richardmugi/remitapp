import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../auth/presentation/widgets/pin_input_widget.dart';
import '../bloc/security_cubit.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  int _step = 0; // 0 = current, 1 = new, 2 = confirm
  String _currentPin = '';
  String _newPin = '';

  final List<_StepInfo> _steps = const [
    _StepInfo(
      title: 'Enter Current PIN',
      subtitle: 'Enter your existing 6-digit PIN',
    ),
    _StepInfo(title: 'Set New PIN', subtitle: 'Choose a new 6-digit PIN'),
    _StepInfo(
      title: 'Confirm New PIN',
      subtitle: 'Re-enter your new PIN to confirm',
    ),
  ];

  void _onPinComplete(String pin) {
    if (_step == 0) {
      setState(() {
        _currentPin = pin;
        _step = 1;
      });
    } else if (_step == 1) {
      setState(() {
        _newPin = pin;
        _step = 2;
      });
    } else {
      if (pin == _newPin) {
        context.read<SecurityCubit>().changePin(
          currentPin: _currentPin,
          newPin: _newPin,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PINs do not match. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() {
          _newPin = '';
          _step = 1;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Change PIN', showBack: true),
      body: BlocConsumer<SecurityCubit, SecurityState>(
        listener: (context, state) {
          if (state is SecurityPinChanged) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('PIN changed successfully!'),
                backgroundColor: AppColors.success,
              ),
            );
            context.pop();
          } else if (state is SecurityError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
            setState(() {
              _currentPin = '';
              _newPin = '';
              _step = 0;
            });
          }
        },
        builder: (context, state) {
          final isLoading = state is SecurityPinChanging;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildStepIndicator(),
                const SizedBox(height: 48),
                _buildStepContent(isLoading),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: List.generate(3, (i) {
        final isCompleted = i < _step;
        final isActive = i == _step;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 4,
                  decoration: BoxDecoration(
                    color: isCompleted || isActive
                        ? AppColors.primary
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (i < 2) const SizedBox(width: 4),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStepContent(bool isLoading) {
    final info = _steps[_step];

    return Column(
      key: ValueKey(_step),
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            _step == 0
                ? Icons.lock_open_rounded
                : _step == 1
                ? Icons.lock_reset_rounded
                : Icons.check_circle_outline_rounded,
            color: Colors.white,
            size: 32,
          ),
        ).animate().scale(
          begin: const Offset(0.8, 0.8),
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
        ),
        const SizedBox(height: 24),
        Text(
          info.title,
          style: AppTextStyles.heading3,
          textAlign: TextAlign.center,
        ).animate(delay: 50.ms).fadeIn(duration: 300.ms),
        const SizedBox(height: 8),
        Text(
          info.subtitle,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ).animate(delay: 100.ms).fadeIn(duration: 300.ms),
        const SizedBox(height: 48),
        if (isLoading)
          const CircularProgressIndicator()
        else
          PinInputWidget(
                key: ValueKey('pin_$_step'),
                onCompleted: _onPinComplete,
              )
              .animate(delay: 150.ms)
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.1, end: 0),
        if (_step > 0 && !isLoading) ...[
          const SizedBox(height: 32),
          TextButton(
            onPressed: () => setState(() {
              _step = 0;
              _currentPin = '';
              _newPin = '';
            }),
            child: Text(
              'Start Over',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StepInfo {
  final String title;
  final String subtitle;

  const _StepInfo({required this.title, required this.subtitle});
}
