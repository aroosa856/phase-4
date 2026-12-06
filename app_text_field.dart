import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

/// Figma "Inputs": label above, red border + icon + message on error.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.errorText,
    this.readOnly = false,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.maxLines = 1,
    this.inputFormatters,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? errorText;
  final bool readOnly;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffix;

  OutlineInputBorder _border(Color c, double w) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: c, width: w));

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.bodyLarge),
        const SizedBox(height: Gap.sm),
        TextField(
          controller: controller,
          focusNode: focusNode,
          readOnly: readOnly,
          keyboardType: keyboardType,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: textInputAction,
          maxLines: maxLines,
          inputFormatters: inputFormatters,
          style: t.bodyLarge!.copyWith(color: readOnly ? AppColors.textMuted : AppColors.text),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 16),
            suffixIcon: hasError ? const Icon(Icons.warning_rounded, color: AppColors.error) : suffix,
            enabledBorder: _border(hasError ? AppColors.error : AppColors.borderStrong, hasError ? 2 : 1.5),
            focusedBorder: _border(hasError ? AppColors.error : AppColors.primary, 2),
            border: _border(AppColors.borderStrong, 1.5),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: Gap.sm),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.warning_rounded, size: 16, color: AppColors.error)),
              const SizedBox(width: 6),
              Expanded(child: Text(errorText!, style: t.bodySmall!.copyWith(color: AppColors.error))),
            ]),
          ),
      ],
    );
  }
}
