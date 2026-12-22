import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart' show FLucideIcons;
import 'package:kryonex_address_picker/kryonex_address_picker.dart';
import 'package:kryonex_address_picker/src/widgets/picker_app_bar.dart';

void main() {
  final theme = FTheme.neutral.light.touch;
  final colors = theme.colors;

  Future<void> pump(
    WidgetTester tester, {
    required PickerBackButtonStyle style,
    VoidCallback? onBack,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: textDirection,
          child: FTheme(
            data: theme,
            child: Scaffold(
              appBar: PickerAppBar(
                title: 'Title',
                theme: theme,
                colors: colors,
                backSemanticLabel: 'Back',
                onBack: onBack ?? () {},
                backButtonStyle: style,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Container the back button draws for its outlined/filled circle (absent for
  // the plain style).
  Finder circle() => find.byKey(pickerBackButtonCircleKey);

  BoxDecoration decoration(WidgetTester tester) =>
      tester.widget<Container>(circle()).decoration! as BoxDecoration;

  group('PickerAppBar back button', () {
    testWidgets('plain draws neither border nor fill', (tester) async {
      await pump(tester, style: PickerBackButtonStyle.plain);
      expect(circle(), findsNothing);
    });

    testWidgets('outlined draws a border and no fill', (tester) async {
      await pump(tester, style: PickerBackButtonStyle.outlined);
      final deco = decoration(tester);
      expect(deco.border, isNotNull);
      expect((deco.border as Border).top.color, colors.border);
      expect(deco.color, isNull);
    });

    testWidgets('filled draws a fill and no border', (tester) async {
      await pump(tester, style: PickerBackButtonStyle.filled);
      final deco = decoration(tester);
      expect(deco.color, colors.secondary);
      expect(deco.border, isNull);
    });

    testWidgets('keeps a >= 48dp tap target across styles', (tester) async {
      for (final style in PickerBackButtonStyle.values) {
        await pump(tester, style: style);
        final size = tester.getSize(
          find
              .descendant(
                of: find.byType(InkResponse),
                matching: find.byType(SizedBox),
              )
              .first,
        );
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('tap invokes onBack', (tester) async {
      var tapped = false;
      await pump(
        tester,
        style: PickerBackButtonStyle.outlined,
        onBack: () => tapped = true,
      );
      await tester.tap(find.byType(InkResponse));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('exposes a single button semantics node with label + tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, style: PickerBackButtonStyle.outlined);

      expect(
        tester.getSemantics(find.byType(InkResponse)),
        matchesSemantics(
          isButton: true,
          label: 'Back',
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('mirrors the icon under RTL', (tester) async {
      await pump(
        tester,
        style: PickerBackButtonStyle.plain,
        textDirection: TextDirection.rtl,
      );
      expect(find.byIcon(FLucideIcons.arrowRight), findsOneWidget);
      expect(find.byIcon(FLucideIcons.arrowLeft), findsNothing);
    });

    testWidgets('shows the back icon under LTR', (tester) async {
      await pump(tester, style: PickerBackButtonStyle.plain);
      expect(find.byIcon(FLucideIcons.arrowLeft), findsOneWidget);
      expect(find.byIcon(FLucideIcons.arrowRight), findsNothing);
    });
  });
}
