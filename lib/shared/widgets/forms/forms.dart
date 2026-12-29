import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Label shown above a form control.
class VilioFormLabel extends StatelessWidget {
  const VilioFormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: VilioTypography.textTheme.labelMedium);
}

/// Labelled text input. Borders come from the app theme.
class VilioTextField extends StatelessWidget {
  const VilioTextField({
    super.key,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    required this.label,
    this.hint,
    this.errorText,
    this.controller,
    this.onChanged,
    this.validator,
    this.keyboardType,
    this.enabled = true,
    this.obscureText = false,
    this.suffix,
  });

  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final String label;
  final String? hint;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool enabled;
  final bool obscureText;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      VilioFormLabel(label),
      const SizedBox(height: VilioSpacing.xs),
      TextFormField(
        controller: controller,
        onChanged: onChanged,
        validator: validator,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        onFieldSubmitted: onSubmitted,
        keyboardType: keyboardType,
        enabled: enabled,
        obscureText: obscureText,
        decoration: InputDecoration(
          hintText: hint,
          errorText: errorText,
          errorStyle: VilioTypography.textTheme.bodySmall?.copyWith(
            color: VilioColors.error,
            fontWeight: VilioTypography.medium,
          ),
          suffixIcon: suffix,
        ),
      ),
    ],
  );
}

/// Text field with a show or hide password toggle.
class VilioPasswordField extends StatefulWidget {
  const VilioPasswordField({
    super.key,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    required this.label,
    this.errorText,
    this.controller,
    this.onChanged,
    this.validator,
    this.enabled = true,
  });

  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final String label;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool enabled;

  @override
  State<VilioPasswordField> createState() => _VilioPasswordFieldState();
}

class _VilioPasswordFieldState extends State<VilioPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => VilioTextField(
    label: widget.label,
    errorText: widget.errorText,
    controller: widget.controller,
    onChanged: widget.onChanged,
    validator: widget.validator,
    textInputAction: widget.textInputAction,
    autofillHints: widget.autofillHints,
    onSubmitted: widget.onSubmitted,
    enabled: widget.enabled,
    obscureText: _hidden,
    suffix: IconButton(
      tooltip: _hidden ? 'Show password' : 'Hide password',
      icon: Icon(
        _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
      onPressed: () => setState(() => _hidden = !_hidden),
    ),
  );
}

/// Filled search input with a clear button.
class VilioSearchField extends StatelessWidget {
  const VilioSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(VilioRadius.field),
      borderSide: BorderSide.none,
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: VilioColors.surfaceMuted,
          enabledBorder: border,
          prefixIcon: const Icon(Icons.search, size: VilioIconSize.md),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close, size: VilioIconSize.sm),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                ),
        ),
      ),
    );
  }
}

/// Green pill switch. A null [onChanged] disables it.
class VilioSwitch extends StatelessWidget {
  const VilioSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Switch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: VilioColors.primary,
      inactiveTrackColor: VilioColors.disabled,
      thumbColor: const WidgetStatePropertyAll(VilioColors.surface),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
  );
}

/// Selectable option row with a radio dot.
class VilioRadioButton extends StatelessWidget {
  const VilioRadioButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? VilioColors.primarySoft : null,
        foregroundColor: selected ? VilioColors.primary : VilioColors.text,
        side: BorderSide(
          color: selected ? VilioColors.primary : VilioColors.border,
        ),
        minimumSize: const Size.fromHeight(VilioSizes.touchTarget),
        padding: const EdgeInsets.symmetric(horizontal: VilioSpacing.xl),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VilioRadius.control),
        ),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: VilioColors.surface,
              border: Border.all(
                color: selected ? VilioColors.primary : VilioColors.border,
                width: selected ? 7 : 2,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Round checkbox.
class VilioCheckbox extends StatelessWidget {
  const VilioCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Checkbox(
      value: value,
      onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
      shape: const CircleBorder(),
      activeColor: VilioColors.primary,
      side: const BorderSide(
        color: VilioColors.border,
        width: VilioElevation.focusWidth,
      ),
    ),
  );
}
