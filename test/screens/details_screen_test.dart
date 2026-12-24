import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';
import 'package:kryonex_address_picker/src/screens/address_detail_screen.dart';
import 'package:kryonex_address_picker/src/widgets/label_chips.dart';

import '../_support/fixtures.dart';
import '../_support/map_http_overrides.dart';

Future<void> advance(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 75));
  }
}

Future<DetailsResult?> pumpDetails(
  WidgetTester tester, {
  AddressPickerConfig config = const AddressPickerConfig(),
  VoidCallback? onChange,
  void Function(DetailsResult)? onSave,
  AddressLabelType? initialLabelType,
  String? initialLabel,
}) async {
  DetailsResult? captured;
  // Tall surface so the whole page (incl. label + receiver sections) lays out
  // and the lazy ListView builds every row for finders/taps.
  await tester.binding.setSurfaceSize(const Size(900, 2200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: DetailsScreen(
        config: config,
        address: buildAddress(),
        initialLabelType: initialLabelType,
        initialLabel: initialLabel,
        onChange: onChange ?? () {},
        onSave: (r) {
          captured = r;
          onSave?.call(r);
        },
      ),
    ),
  );
  await advance(tester);
  return captured;
}

Finder customLabelField() => find.descendant(
  of: find.byType(CustomLabelField),
  matching: find.byType(EditableText),
);

FilledButton saveButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installMapHttpOverrides();

  group('DetailsScreen', () {
    group('initial label (0.2.2)', () {
      const config = AddressPickerConfig(
        detailFields: [AddressFieldSpec.houseAndFloor],
      );

      Future<void> fillAndSave(WidgetTester tester) async {
        await tester.enterText(find.byType(EditableText).first, '12A');
        await advance(tester);
        await tester.tap(find.text('Save address'));
        await advance(tester);
      }

      testWidgets('initialLabelType preselects the chip and is returned', (
        tester,
      ) async {
        DetailsResult? result;
        await pumpDetails(
          tester,
          config: config,
          initialLabelType: AddressLabelType.work,
          onSave: (r) => result = r,
        );
        await fillAndSave(tester);

        expect(result!.labelType, AddressLabelType.work);
        expect(result!.label, 'Work');
      });

      testWidgets('Other + initialLabel prefills the custom field', (
        tester,
      ) async {
        DetailsResult? result;
        await pumpDetails(
          tester,
          config: config,
          initialLabelType: AddressLabelType.other,
          initialLabel: "Mom's place",
          onSave: (r) => result = r,
        );

        expect(find.byType(CustomLabelField), findsOneWidget);
        expect(
          tester.widget<EditableText>(customLabelField()).controller.text,
          "Mom's place",
        );

        await fillAndSave(tester);
        expect(result!.labelType, AddressLabelType.other);
        expect(result!.label, "Mom's place");
      });

      testWidgets('initialLabel equal to the default Other name is not '
          'prefilled', (tester) async {
        await pumpDetails(
          tester,
          config: config,
          initialLabelType: AddressLabelType.other,
          initialLabel: 'Other',
        );

        expect(
          tester.widget<EditableText>(customLabelField()).controller.text,
          isEmpty,
        );
      });

      testWidgets('initialLabelType missing from labelOptions is ignored', (
        tester,
      ) async {
        DetailsResult? result;
        await pumpDetails(
          tester,
          config: const AddressPickerConfig(
            detailFields: [AddressFieldSpec.houseAndFloor],
            labelOptions: [AddressLabelType.home, AddressLabelType.other],
          ),
          initialLabelType: AddressLabelType.work,
          onSave: (r) => result = r,
        );
        await fillAndSave(tester);

        expect(result!.labelType, isNull);
        expect(result!.label, isNull);
      });
    });

    group('requireAddressLabel', () {
      testWidgets('save disabled until a label chip is selected', (
        tester,
      ) async {
        await pumpDetails(
          tester,
          config: const AddressPickerConfig(
            detailFields: [AddressFieldSpec.houseAndFloor],
            requireAddressLabel: true,
          ),
        );
        await tester.enterText(find.byType(EditableText).first, '12A');
        await advance(tester);
        expect(saveButton(tester).onPressed, isNull);

        await tester.tap(find.text('Home'));
        await advance(tester);
        expect(saveButton(tester).onPressed, isNotNull);
      });

      testWidgets('ignored when the label section is hidden', (tester) async {
        await pumpDetails(
          tester,
          config: const AddressPickerConfig(
            detailFields: [AddressFieldSpec.houseAndFloor],
            requireAddressLabel: true,
            showAddressLabel: false,
          ),
        );
        await tester.enterText(find.byType(EditableText).first, '12A');
        await advance(tester);
        expect(saveButton(tester).onPressed, isNotNull);
      });

      testWidgets('preselected initialLabelType satisfies the requirement', (
        tester,
      ) async {
        await pumpDetails(
          tester,
          config: const AddressPickerConfig(
            detailFields: [AddressFieldSpec.houseAndFloor],
            requireAddressLabel: true,
          ),
          initialLabelType: AddressLabelType.home,
        );
        await tester.enterText(find.byType(EditableText).first, '12A');
        await advance(tester);
        expect(saveButton(tester).onPressed, isNotNull);
      });
    });

    testWidgets('save disabled until required fields filled', (tester) async {
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(
          detailFields: [AddressFieldSpec.houseAndFloor],
        ),
      );

      expect(saveButton(tester).onPressed, isNull);

      await tester.enterText(find.byType(EditableText).first, '12A');
      await advance(tester);

      expect(saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('selected label chip is returned in the result', (
      tester,
    ) async {
      DetailsResult? result;
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(
          detailFields: [AddressFieldSpec.houseAndFloor],
        ),
        onSave: (r) => result = r,
      );

      await tester.enterText(find.byType(EditableText).first, '12A');
      await advance(tester);

      await tester.tap(find.text('Work'));
      await advance(tester);

      await tester.tap(find.text('Save address'));
      await advance(tester);

      expect(result, isNotNull);
      expect(result!.labelType, AddressLabelType.work);
      expect(result!.label, 'Work');
    });

    testWidgets('custom-label field only shows when Other is selected', (
      tester,
    ) async {
      await pumpDetails(tester);

      expect(find.text('Label name'), findsNothing);

      await tester.tap(find.text('Other'));
      await advance(tester);
      expect(find.text('Label name'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await advance(tester);
      expect(find.text('Label name'), findsNothing);
    });

    testWidgets('custom text is returned as the label with labelType other', (
      tester,
    ) async {
      DetailsResult? result;
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(
          detailFields: [AddressFieldSpec.houseAndFloor],
        ),
        onSave: (r) => result = r,
      );

      await tester.enterText(find.byType(EditableText).first, '12A');
      await advance(tester);
      await tester.tap(find.text('Other'));
      await advance(tester);
      // The custom-label field is the last EditableText on the page.
      await tester.enterText(customLabelField(), "Mom's place");
      await advance(tester);

      await tester.tap(find.text('Save address'));
      await advance(tester);

      expect(result!.label, "Mom's place");
      expect(result!.labelType, AddressLabelType.other);
    });

    testWidgets('empty custom text falls back to the default Other label', (
      tester,
    ) async {
      DetailsResult? result;
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(
          detailFields: [AddressFieldSpec.houseAndFloor],
        ),
        onSave: (r) => result = r,
      );

      await tester.enterText(find.byType(EditableText).first, '12A');
      await advance(tester);
      await tester.tap(find.text('Other'));
      await advance(tester);
      await tester.tap(find.text('Save address'));
      await advance(tester);

      expect(result!.label, 'Other');
      expect(result!.labelType, AddressLabelType.other);
    });

    testWidgets(
      'switching to Home hides the field and returns the Home label',
      (tester) async {
        DetailsResult? result;
        await pumpDetails(
          tester,
          config: const AddressPickerConfig(
            detailFields: [AddressFieldSpec.houseAndFloor],
          ),
          onSave: (r) => result = r,
        );

        await tester.enterText(find.byType(EditableText).first, '12A');
        await advance(tester);
        await tester.tap(find.text('Other'));
        await advance(tester);
        await tester.enterText(customLabelField(), "Mom's place");
        await advance(tester);
        await tester.tap(find.text('Home'));
        await advance(tester);

        expect(find.text('Label name'), findsNothing);

        await tester.tap(find.text('Save address'));
        await advance(tester);

        expect(result!.label, 'Home');
        expect(result!.labelType, AddressLabelType.home);
      },
    );

    testWidgets('custom label is limited to 30 characters', (tester) async {
      DetailsResult? result;
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(
          detailFields: [AddressFieldSpec.houseAndFloor],
        ),
        onSave: (r) => result = r,
      );

      await tester.enterText(find.byType(EditableText).first, '12A');
      await advance(tester);
      await tester.tap(find.text('Other'));
      await advance(tester);
      await tester.enterText(
        customLabelField(),
        'a' * 40, // 40 chars entered, 30 enforced.
      );
      await advance(tester);
      await tester.tap(find.text('Save address'));
      await advance(tester);

      expect(result!.label!.length, 30);
    });

    testWidgets('receiver section hidden when showReceiverDetails false', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(showReceiverDetails: false),
      );

      expect(find.text('Add receiver details'), findsNothing);
      expect(find.text("Receiver's Name"), findsNothing);
    });

    testWidgets(
      'label section hidden when showAddressLabel false; labelType null on save',
      (tester) async {
        DetailsResult? result;
        await pumpDetails(
          tester,
          config: const AddressPickerConfig(
            showAddressLabel: false,
            detailFields: [AddressFieldSpec.houseAndFloor],
          ),
          onSave: (r) => result = r,
        );

        expect(find.text('Add address label'), findsNothing);
        expect(find.text('Work'), findsNothing);

        await tester.enterText(find.byType(EditableText).first, '12A');
        await advance(tester);
        await tester.tap(find.text('Save address'));
        await advance(tester);

        expect(result, isNotNull);
        expect(result!.labelType, isNull);
        expect(result!.label, isNull);
      },
    );

    testWidgets('both label and receiver hidden still allows save', (
      tester,
    ) async {
      DetailsResult? result;
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(
          showAddressLabel: false,
          showReceiverDetails: false,
          detailFields: [AddressFieldSpec.houseAndFloor],
        ),
        onSave: (r) => result = r,
      );

      expect(find.text('Add address label'), findsNothing);
      expect(find.text('Add receiver details'), findsNothing);

      await tester.enterText(find.byType(EditableText).first, '12A');
      await advance(tester);
      expect(saveButton(tester).onPressed, isNotNull);

      await tester.tap(find.text('Save address'));
      await advance(tester);

      expect(result, isNotNull);
      expect(result!.labelType, isNull);
      expect(result!.receiver, isNull);
    });

    testWidgets('contacts icon hidden when onPickContact is null', (
      tester,
    ) async {
      await pumpDetails(tester);
      expect(find.byIcon(FLucideIcons.contact), findsNothing);
    });

    testWidgets('contacts icon fills name and phone when picked', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        config: AddressPickerConfig(
          onPickContact: () async => (name: 'Jane Doe', phone: '9876543210'),
        ),
      );

      expect(find.byIcon(FLucideIcons.contact), findsOneWidget);

      await tester.tap(find.byIcon(FLucideIcons.contact));
      await advance(tester);

      expect(find.text('Jane Doe'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
    });

    testWidgets('dial code prefix is shown on the phone field', (tester) async {
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(dialCode: '+44'),
      );
      expect(find.text('+44'), findsOneWidget);
    });

    testWidgets('receiver details are returned on save', (tester) async {
      DetailsResult? result;
      await pumpDetails(
        tester,
        config: const AddressPickerConfig(
          detailFields: [AddressFieldSpec.houseAndFloor],
        ),
        onSave: (r) => result = r,
      );

      // House field (required) then receiver name + phone.
      await tester.enterText(find.byType(EditableText).at(0), '12A');
      await tester.enterText(find.byType(EditableText).at(1), 'Sam');
      await tester.enterText(find.byType(EditableText).at(2), '5551234');
      await advance(tester);

      await tester.tap(find.text('Save address'));
      await advance(tester);

      expect(result!.receiver?.name, 'Sam');
      expect(result!.receiver?.phone, '5551234');
      expect(result!.receiver?.dialCode, '+91');
    });

    testWidgets('Change invokes onChange', (tester) async {
      var changed = false;
      await pumpDetails(tester, onChange: () => changed = true);

      await tester.tap(find.text('Change'));
      await advance(tester);

      expect(changed, isTrue);
    });

    testWidgets('localized required message shown when cleared', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        config: AddressPickerConfig(
          detailFields: const [AddressFieldSpec.houseAndFloor],
          strings: AddressPickerStrings(
            fieldRequired: (label) => 'MUST FILL $label',
          ),
        ),
      );

      // Type then clear the required field → touched + empty → error shows.
      await tester.enterText(find.byType(EditableText).first, 'x');
      await advance(tester);
      await tester.enterText(find.byType(EditableText).first, '');
      await advance(tester);

      expect(find.text('MUST FILL House No. & Floor'), findsOneWidget);
    });
  });
}
