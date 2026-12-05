import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fithubz/core/theme/app_colors.dart';

/// A compact "−  10 reps  +" control.
///
/// Tap − or + to change the value by [step]; tap the number itself to type
/// an exact value. Values outside [min] and [max] are not allowed.
class ValueStepper extends StatelessWidget {
  const ValueStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.step,
    required this.min,
    required this.max,
    this.unit = '',
    this.label,
    this.format,
    this.decimal = false,
  });

  /// `null` shows [format]'s text for null (e.g. "BW" for bodyweight).
  final double? value;
  final ValueChanged<double?> onChanged;
  final double step;
  final double min;
  final double max;
  final String unit;

  /// Shown above the value, e.g. "Reps".
  final String? label;

  /// Custom text for the value. Default: the number without ".0".
  final String Function(double? value)? format;

  /// Allows decimals when typing (weights, distances).
  final bool decimal;

  String _text() {
    if (format != null) return format!(value);
    final v = value;
    if (v == null) return '–';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  void _change(double delta) {
    final next = ((value ?? 0) + delta).clamp(min, max).toDouble();
    onChanged(next);
  }

  Future<void> _type(BuildContext context) async {
    final controller = TextEditingController(
      text: value == null ? '' : _text().replaceAll(RegExp(r'[^0-9.,\-]'), ''),
    );
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(label ?? 'Value'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal, signed: min < 0),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.,\-]' : r'[0-9\-]')),
          ],
          decoration: InputDecoration(suffixText: unit),
          onSubmitted: (text) => Navigator.pop(dialogContext, text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    final text = result.trim().replaceAll(',', '.');
    if (text.isEmpty) {
      // Empty means "no value" where that is allowed (e.g. bodyweight).
      if (format != null) onChanged(null);
      return;
    }
    final parsed = double.tryParse(text);
    if (parsed != null) onChanged(parsed.clamp(min, max).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              label!,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RoundButton(icon: Icons.remove, onTap: () => _change(-step)),
              InkWell(
                onTap: () => _type(context),
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      unit.isEmpty || value == null ? _text() : '${_text()} $unit',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ),
              ),
              _RoundButton(icon: Icons.add, onTap: () => _change(step)),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 22,
      child: SizedBox(
        width: 36,
        height: 40,
        child: Icon(icon, size: 18, color: AppColors.accentBright),
      ),
    );
  }
}
