import 'package:coach_studio/core/icons/app_icon.dart';
import 'package:coach_studio/core/icons/app_icons.dart';
import 'dart:async';

import 'package:coach_studio/core/localization/formatters/app_number_formatter.dart';
import 'package:coach_studio/core/theme/app_colors.dart';
import 'package:coach_studio/core/theme/app_radius.dart';
import 'package:coach_studio/core/theme/app_text_styles.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Numeric field that can be typed into AND stepped with − / +.
///
/// Both ways edit the SAME [controller]:
///  * typing is free (Persian / Arabic / Latin digits, one decimal separator
///    when [allowDecimal]);
///  * − / + start from whatever is typed right now, clamp to [min]..[max]
///    and write the result back to the text field. Holding a button repeats.
///  * an empty / unparsable text starts from [startValue].
///
/// The buttons never take focus away from the text field, so the keyboard
/// stays open while stepping. Validation (empty = valid) runs through the
/// enclosing [Form]; read the value with [tryParse].
class AppNumberInput extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final double min;
  final double max;
  final double step;

  /// Value the first − / + press starts from when the field is empty.
  final double startValue;
  final bool allowDecimal;
  final String errorMessage;
  final bool enabled;

  const AppNumberInput({
    super.key,
    required this.controller,
    required this.label,
    required this.min,
    required this.max,
    required this.startValue,
    required this.errorMessage,
    this.step = 1,
    this.allowDecimal = false,
    this.enabled = true,
  });

  /// Parses any digit script; null for empty / invalid text.
  static double? tryParse(String? raw) {
    final text = AppNumberFormatter.toEnglish(
      raw,
    ).trim().replaceAll(RegExp('[٫,]'), '.');
    return double.tryParse(text);
  }

  @override
  State<AppNumberInput> createState() => _AppNumberInputState();
}

class _AppNumberInputState extends State<AppNumberInput> {
  static const double _height = 48;

  static final TextStyle _valueStyle = AppTextStyles.titleMedium.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w800,
  );

  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() => _focused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  String? _validate(String? raw) {
    final text = AppNumberFormatter.toEnglish(raw).trim();
    if (text.isEmpty) return null;

    if (!widget.allowDecimal && !RegExp(r'^\d+$').hasMatch(text)) {
      return widget.errorMessage;
    }
    final value = AppNumberInput.tryParse(text);
    if (value == null || value < widget.min || value > widget.max) {
      return widget.errorMessage;
    }
    return null;
  }

  String _format(double value) {
    if (!widget.allowDecimal || value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  void _step(FormFieldState<String> field, int direction) {
    final current = AppNumberInput.tryParse(widget.controller.text);
    var next = current == null
        ? widget.startValue
        : current + direction * widget.step;
    next = next.clamp(widget.min, widget.max).toDouble();
    next = (next * 10).round() / 10; // no 0.1 + 0.2 drift

    final text = _format(next);
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    field.didChange(text);
  }

  @override
  Widget build(BuildContext context) {
    final formatters = <TextInputFormatter>[
      FilteringTextInputFormatter.allow(
        RegExp(widget.allowDecimal ? r'[0-9۰-۹٠-٩.,٫]' : r'[0-9۰-۹٠-٩]'),
      ),
      LengthLimitingTextInputFormatter(widget.allowDecimal ? 6 : 4),
    ];

    return FormField<String>(
      initialValue: widget.controller.text,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) => _validate(widget.controller.text),
      builder: (field) {
        final hasError = field.hasError;
        final borderColor = hasError
            ? AppColors.error
            : (_focused ? AppColors.secondary : Colors.transparent);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
              child: Text(
                widget.label,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary.withValues(alpha: 0.8),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) {
                final current = AppNumberInput.tryParse(value.text);
                final canDecrease =
                    widget.enabled && (current == null || current > widget.min);
                final canIncrease =
                    widget.enabled && (current == null || current < widget.max);

                // First child = reading-start edge (right in RTL):
                // "+" then "−", then the field box with the typed value.
                return Row(
                  children: [
                    _StepButton(
                      icon: AppIcons.increase,
                      semanticLabel: 'افزایش ${widget.label}',
                      enabled: canIncrease,
                      onStep: () => _step(field, 1),
                    ),
                    const SizedBox(width: 8),
                    _StepButton(
                      icon: AppIcons.decrease,
                      semanticLabel: 'کاهش ${widget.label}',
                      enabled: canDecrease,
                      onStep: () => _step(field, -1),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        height: _height,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.field),
                          border: Border.all(
                            color: borderColor,
                            width: (_focused || hasError) ? 1.5 : 1,
                          ),
                        ),
                        child: TextField(
                          controller: widget.controller,
                          focusNode: _focusNode,
                          enabled: widget.enabled,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: widget.allowDecimal,
                          ),
                          inputFormatters: formatters,
                          onChanged: field.didChange,
                          cursorColor: AppColors.secondaryDark,
                          style: _valueStyle,
                          decoration: InputDecoration(
                            // Faint default: what − / + start from when empty.
                            hintText: _format(widget.startValue),
                            hintStyle: _valueStyle.copyWith(
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.28,
                              ),
                            ),
                            isDense: true,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Round − / + button: one step on press, repeats while held.
///
/// Built on a raw [Listener] (no gesture arena), so a press, a long press and
/// a text-field tap can never fight each other, and it never steals focus.
class _StepButton extends StatefulWidget {
  final AppIconData icon;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onStep;

  const _StepButton({
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onStep,
  });

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  static const _holdDelay = Duration(milliseconds: 380);
  static const _repeatEvery = Duration(milliseconds: 70);

  Timer? _delay;
  Timer? _repeat;

  void _start() {
    if (!widget.enabled) return;
    widget.onStep();
    _delay = Timer(_holdDelay, () {
      _repeat = Timer.periodic(_repeatEvery, (_) {
        if (!mounted || !widget.enabled) return _stop();
        widget.onStep();
      });
    });
  }

  void _stop() {
    _delay?.cancel();
    _repeat?.cancel();
    _delay = null;
    _repeat = null;
  }

  @override
  void didUpdateWidget(covariant _StepButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _stop();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel,
      excludeSemantics: true,
      onTap: widget.enabled ? widget.onStep : null,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _start(),
        onPointerUp: (_) => _stop(),
        onPointerCancel: (_) => _stop(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 44,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.enabled
                ? AppColors.secondarySoft
                : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          child: AppIcon(
            icon: widget.icon,
            size: 18,
            color: widget.enabled
                ? AppColors.accentDark
                : AppColors.textPrimary.withValues(alpha: 0.25),
            strokeWidth: 2.4,
          ),
        ),
      ),
    );
  }
}
