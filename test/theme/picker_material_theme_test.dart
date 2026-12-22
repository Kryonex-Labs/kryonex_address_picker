import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:kryonex_address_picker/src/theme/material_bridge.dart';
import 'package:kryonex_address_picker/src/models/address_picker_strings.dart';
import 'package:kryonex_address_picker/src/theme/picker_material_theme.dart';
import 'package:kryonex_address_picker/src/widgets/details_sections.dart';

/// A deliberately distinctive host theme. If any of these values show up inside
/// the picker subtree, the ambient Material theme has leaked.
ThemeData ambientTheme() => ThemeData(
  fontFamily: 'AmbientFont',
  brightness: Brightness.dark,
  splashColor: const Color(0xFFFF0000),
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.indigo,
    brightness: Brightness.dark,
  ),
);

void main() {
  final neutral = FTheme.neutral.light.touch;

  group('pickerMaterialTheme', () {
    test('derives from the resolved FThemeData when no host theme', () {
      final material = pickerMaterialTheme(resolved: neutral);

      expect(material.colorScheme.primary, neutral.colors.primary);
      expect(material.colorScheme.surface, neutral.colors.background);
      // forui's toApproximateMaterialTheme disables Material ink splashes.
      expect(material.splashFactory, NoSplash.splashFactory);
      // Gaps forui leaves unset are filled from the resolved colors.
      expect(material.textSelectionTheme.cursorColor, neutral.colors.primary);
      expect(material.snackBarTheme.backgroundColor, neutral.colors.foreground);
      expect(material.popupMenuTheme.color, neutral.colors.background);
    });

    test('honours an explicitly passed host Material theme verbatim', () {
      final host = ThemeData(
        colorScheme: const ColorScheme.light(primary: Color(0xFF123456)),
      );
      final bridged = bridgeFromMaterial(host);

      final material = pickerMaterialTheme(
        resolved: bridged,
        hostMaterialTheme: host,
      );

      expect(material.colorScheme.primary, const Color(0xFF123456));
      // Font family is aligned to the bridged typography.
      expect(
        material.textTheme.bodyMedium?.fontFamily,
        bridged.typography.body.fontFamily,
      );
    });
  });

  group('PickerThemeScope', () {
    testWidgets('Material Theme inside the subtree is the picker theme, not '
        'the ambient host theme', (tester) async {
      late ThemeData inner;

      await tester.pumpWidget(
        MaterialApp(
          theme: ambientTheme(),
          home: PickerThemeScope(
            theme: neutral,
            hostMaterialTheme: null,
            child: Builder(
              builder: (context) {
                inner = Theme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      // Not the ambient theme.
      expect(inner.textTheme.bodyMedium?.fontFamily, isNot('AmbientFont'));
      expect(
        inner.colorScheme.primary,
        isNot(ambientTheme().colorScheme.primary),
      );
      expect(inner.splashFactory, NoSplash.splashFactory);

      // The picker (ForUI neutral) theme.
      expect(inner.colorScheme.primary, neutral.colors.primary);
      expect(inner.colorScheme.surface, neutral.colors.background);

      // Unstyled Material text reads the bridged textTheme foreground colour.
      expect(inner.textTheme.bodyMedium?.color, neutral.colors.foreground);
    });

    testWidgets(
      'exposes the host Material theme primary when it is the source',
      (tester) async {
        const hostPrimary = Color(0xFFBB86FC);
        final host = ThemeData(
          colorScheme: const ColorScheme.dark(primary: hostPrimary),
        );
        late ThemeData inner;

        await tester.pumpWidget(
          MaterialApp(
            theme: ambientTheme(),
            home: PickerThemeScope(
              theme: bridgeFromMaterial(host),
              hostMaterialTheme: host,
              child: Builder(
                builder: (context) {
                  inner = Theme.of(context);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );

        expect(inner.colorScheme.primary, hostPrimary);
      },
    );

    testWidgets(
      'Text(dialCode) draws from the picker typography, not ambient',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ambientTheme(),
            home: PickerThemeScope(
              theme: neutral,
              hostMaterialTheme: null,
              child: Scaffold(
                body: ReceiverFields(
                  name: TextEditingController(),
                  phone: TextEditingController(),
                  strings: const AddressPickerStrings(),
                  dialCode: '+91',
                  onPickContact: null,
                  theme: neutral,
                  colors: neutral.colors,
                ),
              ),
            ),
          ),
        );

        final dialText = tester.widget<Text>(find.text('+91'));
        expect(dialText.style?.color, neutral.colors.foreground);
        expect(dialText.style?.fontSize, neutral.typography.body.sm.fontSize);
      },
    );
  });
}
