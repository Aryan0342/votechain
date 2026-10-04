import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/error_messages.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/votechain_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/phone_numbers.dart';

/// Phone number input with a country code picker.
///
/// Reports the whole number (`+923001234567`, or '' while empty) through
/// [onChanged]. The number is checked when the voter leaves the field; a
/// message from the form ([errorText]) is shown in the same place.
class PhoneField extends StatefulWidget {
  const PhoneField({
    super.key,
    required this.label,
    required this.onChanged,
    this.focusNode,
    this.errorText,
    this.textInputAction,
    this.initialNumber = '',
  });

  /// A number typed earlier (`+923001234567`), shown again when the form is reopened.
  final String initialNumber;

  final String label;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;
  final String? errorText;
  final TextInputAction? textInputAction;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  late final FocusNode _node = widget.focusNode ?? FocusNode();
  final _controller = TextEditingController();
  PhoneCountry _country = PhoneNumbers.pakistan;
  String? _blurError;

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);

    final earlier = widget.initialNumber;
    if (earlier.isNotEmpty) {
      final country = PhoneNumbers.countryOf(earlier);
      if (country != null) {
        _country = country;
        final digits = earlier.replaceAll(RegExp(r'\D'), '');
        _controller.text = digits.substring(country.dialCode.length);
      }
    }
  }

  @override
  void dispose() {
    _node.removeListener(_onFocus);
    if (widget.focusNode == null) _node.dispose();
    _controller.dispose();
    super.dispose();
  }

  String get _number => PhoneNumbers.join(_country, _controller.text);

  void _onFocus() {
    if (_node.hasFocus) return;
    // Left the field: say now if the number cannot be right.
    final typed = _controller.text.trim().isNotEmpty;
    final issue = typed ? PhoneNumbers.check(_number) : null;
    setState(() {
      _blurError = issue == null ? null : PhoneNumbers.message(issue);
    });
  }

  void _changed(String _) {
    if (_blurError != null) setState(() => _blurError = null);
    widget.onChanged(_number);
  }

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<PhoneCountry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _CountrySheet(selected: _country),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _country = picked;
      _blurError = null;
    });
    widget.onChanged(_number);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = widget.errorText ??
        (_blurError == null ? null : context.localize(_blurError!));

    return VoteChainTextField(
      label: widget.label,
      hint: '300 1234567',
      icon: AppIcons.call,
      latinInput: true,
      controller: _controller,
      focusNode: _node,
      errorText: error,
      keyboardType: TextInputType.phone,
      textInputAction: widget.textInputAction,
      onChanged: _changed,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        // A leading 0 is allowed (0300...) and dropped when the number is used.
        LengthLimitingTextInputFormatter(_country.maxDigits + 1),
      ],
      autofillHints: const [AutofillHints.telephoneNumberNational],
      prefix: Semantics(
        button: true,
        label: l10n.phoneCountryTooltip,
        child: InkWell(
          onTap: _pickCountry,
          borderRadius: BorderRadius.circular(AppRadius.input),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              end: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_country.flag, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  _country.plusCode,
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  color: AppColors.onSurfaceVariant,
                ),
                Container(
                  width: 1,
                  height: 24,
                  margin:
                      const EdgeInsetsDirectional.only(start: AppSpacing.xs),
                  color: AppColors.outlineVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountrySheet extends StatelessWidget {
  const _CountrySheet({required this.selected});

  final PhoneCountry selected;

  @override
  Widget build(BuildContext context) {
    final urdu = Localizations.localeOf(context).languageCode == 'ur';
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                context.l10n.phoneCountryTitle,
                style: textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final country in PhoneNumbers.countries)
                    ListTile(
                      leading: Text(
                        country.flag,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(urdu ? country.nameUr : country.nameEn),
                      trailing: Text(
                        country.plusCode,
                        textDirection: TextDirection.ltr,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      selected: country.iso == selected.iso,
                      selectedColor: AppColors.primaryDisplay,
                      onTap: () => Navigator.of(context).pop(country),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
