import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../models/address_attribute.dart';
import '../models/address_details.dart';
import '../models/address_field_spec.dart';
import '../models/address_label_type.dart';
import '../models/receiver.dart';
import '../models/structured_address.dart';
import '../theme/material_bridge.dart';
import '../theme/picker_material_theme.dart';
import '../theme/picker_theme.dart';
import '../widgets/dashed_divider.dart';
import '../widgets/detail_field.dart';
import '../widgets/details_sections.dart';
import '../widgets/label_chips.dart';
import '../widgets/picker_app_bar.dart';

/// The collected result of the detail screen, handed back to the picker flow.
class DetailsResult {
  const DetailsResult({
    required this.details,
    this.label,
    this.labelType,
    this.receiver,
  });

  final AddressDetails details;
  final String? label;
  final AddressLabelType? labelType;
  final Receiver? receiver;
}

/// Full-page "Add Address Details" screen: a non-interactive map preview, an
/// address summary with a "Change" action, the configurable detail fields, a
/// single-select label chip row, an optional receiver section, and a sticky
/// save button that stays disabled until the required fields are valid.
class DetailsScreen extends HookWidget {
  const DetailsScreen({
    super.key,
    required this.config,
    required this.address,
    required this.onChange,
    required this.onSave,
    this.initialLabelType,
    this.initialLabel,
  });

  /// Picker configuration.
  final AddressPickerConfig config;

  /// The confirmed address from the map-pin screen.
  final StructuredAddress address;

  /// Called when the user taps "Change" — pops back to the map-pin screen.
  final VoidCallback onChange;

  /// Called with the collected details when the user saves.
  final ValueChanged<DetailsResult> onSave;

  /// Label chip preselected on open; ignored when not in
  /// [AddressPickerConfig.labelOptions].
  final AddressLabelType? initialLabelType;

  /// Custom label text prefilled when [initialLabelType] is
  /// [AddressLabelType.other].
  final String? initialLabel;

  @override
  Widget build(BuildContext context) {
    final strings = config.strings;
    final fields = config.effectiveDetailFields;

    final controllers = useMemoized(
      () => {
        for (final field in fields)
          field.key: TextEditingController(
            text: field.prefillFrom == null
                ? ''
                : address.readAttribute(field.prefillFrom!) ?? '',
          ),
      },
      [fields, address],
    );
    final receiverName = useTextEditingController();
    final receiverPhone = useTextEditingController();
    final initialType = config.labelOptions.contains(initialLabelType)
        ? initialLabelType
        : null;
    final initialCustom = initialLabel?.trim() ?? '';
    final customLabel = useTextEditingController(
      text:
          initialType == AddressLabelType.other &&
              initialCustom != strings.labelName(AddressLabelType.other)
          ? initialCustom
          : '',
    );
    final customLabelKey = useMemoized(() => GlobalKey());
    final selectedLabel = useState<AddressLabelType?>(initialType);
    final touched = useState<Set<String>>(const {});
    final tick = useState(0);

    useEffect(() {
      void mark(String key) {
        if (!touched.value.contains(key)) {
          touched.value = {...touched.value, key};
        }
        tick.value++;
      }

      final listeners = <String, VoidCallback>{};
      controllers.forEach((key, controller) {
        void listener() => mark(key);
        controller.addListener(listener);
        listeners[key] = listener;
      });
      return () => controllers.forEach(
        (key, controller) => controller.removeListener(listeners[key]!),
      );
    }, [controllers]);

    useEffect(() {
      return () {
        for (final controller in controllers.values) {
          controller.dispose();
        }
      };
    }, [controllers]);

    // Scroll the custom-label field into view when "Other" is picked, so the
    // keyboard doesn't cover it.
    useEffect(() {
      if (selectedLabel.value == AddressLabelType.other) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final ctx = customLabelKey.currentContext;
          if (ctx != null) {
            Scrollable.ensureVisible(
              ctx,
              alignment: 0.5,
              duration: const Duration(milliseconds: 250),
            );
          }
        });
      }
      return null;
    }, [selectedLabel.value]);

    final theme = resolveTheme(
      context,
      forUiTheme: config.theme,
      materialTheme: config.materialTheme,
    );
    final colors = theme.colors;

    final useDarkTiles = switch (config.mapDarkMode) {
      MapDarkMode.auto => colors.brightness == Brightness.dark,
      MapDarkMode.light => false,
      MapDarkMode.dark => true,
    };

    String? errorFor(AddressFieldSpec field) {
      if (!touched.value.contains(field.key)) return null;
      return field.validate(
        controllers[field.key]!.text,
        label: field.resolvedLabel(strings),
        requiredMessage: strings.fieldRequired,
      );
    }

    final labelMissing =
        config.showAddressLabel &&
        config.requireAddressLabel &&
        selectedLabel.value == null;
    final canSave =
        !labelMissing &&
        fields.every(
          (field) =>
              field.validate(
                controllers[field.key]!.text,
                label: field.resolvedLabel(strings),
                requiredMessage: strings.fieldRequired,
              ) ==
              null,
        );

    Future<void> pickContact() async {
      try {
        final picked = await config.onPickContact?.call();
        if (picked == null) return;
        if (!context.mounted) return;
        receiverName.text = picked.name;
        receiverPhone.text = picked.phone;
      } catch (e) {
        // Host callback failed; don't crash the detail screen. No PII logged.
        if (kDebugMode) {
          debugPrint('[AddressPicker] onPickContact error: ${e.runtimeType}');
        }
      }
    }

    void save() {
      if (!canSave) return;
      final values = <String, String?>{};
      for (final field in fields) {
        final value = controllers[field.key]!.text.trim();
        if (value.isNotEmpty) values[field.key] = value;
      }
      Receiver? receiver;
      if (config.showReceiverDetails) {
        final name = receiverName.text.trim();
        final phone = receiverPhone.text.trim();
        if (name.isNotEmpty || phone.isNotEmpty) {
          receiver = Receiver(
            name: name,
            phone: phone,
            dialCode: config.dialCode,
          );
        }
      }
      final label = config.showAddressLabel ? selectedLabel.value : null;
      String? labelText;
      if (label != null) {
        final custom = customLabel.text.trim();
        labelText = label == AddressLabelType.other && custom.isNotEmpty
            ? custom
            : strings.labelName(label);
      }
      onSave(
        DetailsResult(
          details: AddressDetails.fromValues(values),
          label: labelText,
          labelType: label,
          receiver: receiver,
        ),
      );
    }

    return PickerThemeScope(
      theme: theme,
      hostMaterialTheme: config.theme == null ? config.materialTheme : null,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: PickerAppBar(
          title: strings.detailsTitle,
          theme: theme,
          colors: colors,
          backSemanticLabel: strings.back,
          onBack: () => Navigator.of(context).pop(),
          backButtonStyle: config.backButtonStyle,
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    DetailMapPreview(
                      config: config,
                      center: address.latLng,
                      useDarkTiles: useDarkTiles,
                      pinColor: colors.primary,
                      theme: theme,
                    ),
                    const SizedBox(height: 16),
                    AddressSummaryRow(
                      address: address,
                      colors: colors,
                      theme: theme,
                      changeLabel: strings.changeLocation,
                      onChange: onChange,
                    ),
                    const SizedBox(height: 12),
                    DashedDivider(color: colors.border.withValues(alpha: 0.6)),
                    const SizedBox(height: 12),
                    SectionTitle(strings.addAddressSectionTitle, theme, colors),
                    for (final field in fields)
                      DetailField(
                        spec: field,
                        controller: controllers[field.key]!,
                        error: errorFor(field),
                        colors: colors,
                        theme: theme,
                        label: field.resolvedLabel(strings),
                        hint: field.resolvedHint(strings),
                        onSubmitted: save,
                      ),
                    if (config.showAddressLabel) ...[
                      const SizedBox(height: 24),
                      SectionTitle(strings.labelSectionTitle, theme, colors),
                      const SizedBox(height: 12),
                      LabelChips(
                        options: config.labelOptions,
                        selected: selectedLabel.value,
                        onSelected: (type) => selectedLabel.value = type,
                        colors: colors,
                        theme: theme,
                        strings: strings,
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        alignment: Alignment.topCenter,
                        child: selectedLabel.value == AddressLabelType.other
                            ? CustomLabelField(
                                fieldKey: customLabelKey,
                                controller: customLabel,
                                strings: strings,
                                theme: theme,
                                colors: colors,
                                onSubmitted: save,
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                    if (config.showReceiverDetails) ...[
                      const SizedBox(height: 24),
                      SectionTitle(strings.receiverSectionTitle, theme, colors),
                      const SizedBox(height: 12),
                      ReceiverFields(
                        name: receiverName,
                        phone: receiverPhone,
                        strings: strings,
                        dialCode: config.dialCode,
                        onPickContact: config.onPickContact == null
                            ? null
                            : pickContact,
                        theme: theme,
                        colors: colors,
                      ),
                    ],
                  ],
                ),
              ),
              SaveBar(
                label: strings.saveAddress,
                theme: theme,
                colors: colors,
                accent: config.sheetAccentColor ?? colors.primary,
                onSave: canSave ? save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
