import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class PinInputWidget extends StatefulWidget {
  final int length;
  final void Function(String) onCompleted;
  final void Function(String)? onChanged;
  final bool obscure;
  final bool autofocus;

  const PinInputWidget({
    super.key,
    this.length = 6,
    required this.onCompleted,
    this.onChanged,
    this.obscure = true,
    this.autofocus = false,
  });

  @override
  State<PinInputWidget> createState() => PinInputWidgetState();
}

class PinInputWidgetState extends State<PinInputWidget> {
  final _focusNode = FocusNode();
  final _controller = TextEditingController();
  late List<String> _pin;

  @override
  void initState() {
    super.initState();
    _pin = List.filled(widget.length, '');
    _focusNode.addListener(() => setState(() {}));
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focusNode.requestFocus(),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleInput(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    // Clamp to max length
    if (digits.length > widget.length) {
      _controller.text = digits.substring(0, widget.length);
      _controller.selection = TextSelection.collapsed(offset: widget.length);
      return;
    }
    final newPin = List.filled(widget.length, '');
    for (int i = 0; i < digits.length; i++) {
      newPin[i] = digits[i];
    }
    setState(() => _pin = newPin);
    widget.onChanged?.call(digits);
    if (digits.length == widget.length) {
      widget.onCompleted(digits);
      _focusNode.unfocus();
    }
  }

  /// Clears all entered digits and requests focus.
  void clear() {
    _controller.clear();
    setState(() => _pin = List.filled(widget.length, ''));
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  int get _activeIndex {
    final idx = _pin.indexWhere((p) => p.isEmpty);
    return idx == -1 ? widget.length - 1 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final hasFocus = _focusNode.hasFocus;
    return Stack(
      alignment: Alignment.center,
      children: [
        // Visual PIN cells (pointer-transparent so overlay catches taps)
        IgnorePointer(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              widget.length,
              (i) => _PinCell(
                isFilled: _pin[i].isNotEmpty,
                isFocused: hasFocus && i == _activeIndex,
                value: _pin[i],
                obscure: widget.obscure,
              ),
            ),
          ),
        ),
        // Invisible overlay that captures all keyboard input
        Positioned.fill(
          child: Opacity(
            opacity: 0.01,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              maxLength: widget.length,
              autofocus: widget.autofocus,
              onChanged: _handleInput,
              showCursor: false,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PinCell extends StatelessWidget {
  final bool isFilled;
  final bool isFocused;
  final String value;
  final bool obscure;

  const _PinCell({
    required this.isFilled,
    required this.isFocused,
    required this.value,
    required this.obscure,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 46,
      height: 56,
      decoration: BoxDecoration(
        color: isFilled
            ? AppColors.primary.withOpacity(0.05)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFocused
              ? AppColors.primary
              : isFilled
              ? AppColors.primaryLight.withOpacity(0.4)
              : AppColors.border,
          width: isFocused ? 2 : 1.5,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Center(
        child: isFilled
            ? obscure
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    )
                  : Text(
                      value,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    )
            : null,
      ),
    );
  }
}
